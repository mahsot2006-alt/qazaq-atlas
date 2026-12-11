import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'design/atlas_contours.dart';

import '../data/atlas_firebase.dart';

class HistoricalEventsScreen extends StatefulWidget {
  const HistoricalEventsScreen({super.key});

  @override
  State<HistoricalEventsScreen> createState() => _HistoricalEventsScreenState();
}

class _HistoricalEventsScreenState extends State<HistoricalEventsScreen> {
  late Future<User?> _session = _connect();
  Stream<QuerySnapshot<Map<String, dynamic>>>? _events;
  String? _ownerUid;
  bool _deleting = false;

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('historical_events');

  Future<User?> _connect() async {
    await AtlasFirebase.ready();
    final auth = FirebaseAuth.instance;
    final current = await auth.authStateChanges().first;
    if (current != null || !AtlasFirebase.local) return current;
    return (await auth.signInAnonymously()).user;
  }

  void _notice(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _edit(
    String uid, [
    QueryDocumentSnapshot<Map<String, dynamic>>? event,
  ]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EventEditor(
        event: event?.data(),
        onSave: (title, description) async {
          final fields = {'title': title, 'description': description};
          if (event == null) {
            await _collection.add({...fields, 'ownerUid': uid});
          } else {
            await event.reference.update(fields);
          }
        },
      ),
    );
    if (saved == true) {
      _notice(event == null ? 'Оқиға қосылды.' : 'Өзгерістер сақталды.');
    }
  }

  Future<void> _delete(
    QueryDocumentSnapshot<Map<String, dynamic>> event,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Оқиғаны жою'),
        content: Text('«${event.data()['title']}» оқиғасын жоясыз ба?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Бас тарту'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Жою'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _deleting = true);
    try {
      await event.reference.delete();
      _notice('Оқиға жойылды.');
    } on FirebaseException {
      _notice('Оқиғаны жою мүмкін болмады.');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Widget _retry(String message) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message, textAlign: TextAlign.center),
        TextButton(
          onPressed: () => setState(() {
            _events = null;
            _session = _connect();
          }),
          child: const Text('Қайталау'),
        ),
      ],
    ),
  );

  Widget _eventList(String uid) {
    if (_events == null || _ownerUid != uid) {
      _ownerUid = uid;
      _events = _collection.where('ownerUid', isEqualTo: uid).snapshots();
    }
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _events,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _retry('Firestore тізімін оқу мүмкін болмады.');
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final events = snapshot.data!.docs.toList()
          ..sort((left, right) {
            final byTitle = (left.data()['title'] as String? ?? '').compareTo(
              right.data()['title'] as String? ?? '',
            );
            return byTitle == 0 ? left.id.compareTo(right.id) : byTitle;
          });
        if (events.isEmpty) {
          return const Center(child: Text('Әзірге оқиғалар жоқ.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          itemCount: events.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final event = events[index];
            final fields = event.data();
            final theme = Theme.of(context);
            return Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fields['title'] as String,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(fields['description'] as String),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton.icon(
                          onPressed: _deleting ? null : () => _edit(uid, event),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Өңдеу'),
                        ),
                        TextButton.icon(
                          onPressed: _deleting ? null : () => _delete(event),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Жою'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<User?>(
    future: _session,
    builder: (context, snapshot) {
      final user = snapshot.data;
      return Scaffold(
        appBar: AppBar(
          foregroundColor: Colors.white,
          titleTextStyle: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: Colors.white),
          flexibleSpace: const AtlasContours(),
          title: const Text('Тарихи оқиғалар'),
        ),
        body: switch (snapshot.connectionState) {
          ConnectionState.done when snapshot.hasError => _retry(
            'Firebase қызметіне қосылу мүмкін болмады.',
          ),
          ConnectionState.done when user == null => _CloudSignIn(
            onSignedIn: (user) => setState(() => _session = Future.value(user)),
          ),
          ConnectionState.done => _eventList(user!.uid),
          _ => const Center(child: CircularProgressIndicator()),
        },
        floatingActionButton:
            user == null || snapshot.connectionState != ConnectionState.done
            ? null
            : FloatingActionButton.extended(
                onPressed: _deleting ? null : () => _edit(user.uid),
                icon: const Icon(Icons.add),
                label: const Text('Оқиға қосу'),
              ),
      );
    },
  );
}

class _EventEditor extends StatefulWidget {
  const _EventEditor({required this.event, required this.onSave});

  final Map<String, dynamic>? event;
  final Future<void> Function(String title, String description) onSave;

  @override
  State<_EventEditor> createState() => _EventEditorState();
}

class _EventEditorState extends State<_EventEditor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(
    text: widget.event?['title'] as String?,
  );
  late final _description = TextEditingController(
    text: widget.event?['description'] as String?,
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(_title.text.trim(), _description.text.trim());
      if (mounted) Navigator.pop(context, true);
    } on FirebaseException {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Деректі сақтау мүмкін болмады.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.event == null ? 'Оқиға қосу' : 'Оқиғаны өңдеу'),
    content: Form(
      key: _form,
      child: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _title,
              autofocus: true,
              enabled: !_saving,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Атауы'),
              validator: (value) =>
                  value!.trim().isEmpty ? 'Атауын енгізіңіз.' : null,
            ),
            TextFormField(
              controller: _description,
              enabled: !_saving,
              minLines: 2,
              maxLines: 4,
              maxLength: 600,
              decoration: const InputDecoration(labelText: 'Сипаттамасы'),
              validator: (value) =>
                  value!.trim().isEmpty ? 'Сипаттамасын енгізіңіз.' : null,
            ),
            if (_error case final error?)
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context, false),
        child: const Text('Бас тарту'),
      ),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: const Text('Сақтау'),
      ),
    ],
  );
}

class _CloudSignIn extends StatefulWidget {
  const _CloudSignIn({required this.onSignedIn});

  final ValueChanged<User> onSignedIn;

  @override
  State<_CloudSignIn> createState() => _CloudSignInState();
}

class _CloudSignInState extends State<_CloudSignIn> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_busy) return;
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _message = 'Электрондық пошта мен құпиясөзді енгізіңіз.');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final result = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text,
      );
      if (mounted) widget.onSignedIn(result.user!);
    } on FirebaseAuthException {
      if (mounted) {
        setState(() {
          _busy = false;
          _message = 'Кіру мүмкін болмады. Деректерді тексеріңіз.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _email,
              enabled: !_busy,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Электрондық пошта'),
            ),
            TextField(
              controller: _password,
              enabled: !_busy,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Құпиясөз'),
              onSubmitted: (_) => _signIn(),
            ),
            const SizedBox(height: 16),
            if (_message case final message?) Text(message),
            FilledButton(
              onPressed: _busy ? null : _signIn,
              child: const Text('Кіру'),
            ),
          ],
        ),
      ),
    ),
  );
}
