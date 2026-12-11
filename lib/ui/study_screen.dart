import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'design/atlas_contours.dart';

import '../data/atlas_firebase.dart';
import '../data/atlas_reference.dart';
import '../data/historical_event.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key, required this.event, required this.kazakh});
  final HistoricalEvent event;
  final bool kazakh;
  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  Future<void>? setup;
  Future<AtlasReference>? reference;
  String tr(String kk, String ru) => widget.kazakh ? kk : ru;
  String? get eventDoi {
    for (final source in widget.event.allSources) {
      final uri = Uri.tryParse(source.url);
      if (uri != null && uri.host == 'doi.org' && uri.path.startsWith('/10.')) {
        return uri.path.substring(1);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      foregroundColor: Colors.white,
      titleTextStyle: Theme.of(context).textTheme.titleLarge
          ?.copyWith(color: Colors.white),
      flexibleSpace: const AtlasContours(),
      title: Text(tr('Оқу жазбасы', 'Учебная заметка')),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          widget.event.title(widget.kazakh),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Text(
          eventDoi == null
              ? tr(
                  'Тарихи карта деректерінің жарияланымы',
                  'Публикация о данных исторической карты',
                )
              : tr(
                  'Оқиға дереккөзінің жарияланымы',
                  'Публикация из источников события',
                ),
        ),
        FutureBuilder<AtlasReference>(
          future: reference,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LinearProgressIndicator();
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (snapshot.hasData)
                  SelectableText(
                    '${snapshot.data!.title}\nDOI: ${snapshot.data!.doi}',
                  ),
                if (snapshot.hasError)
                  Text(
                    tr(
                      'Дерек алынбады. Интернетті тексеріңіз.',
                      'Не удалось получить данные. Проверьте интернет.',
                    ),
                  ),
                TextButton(
                  onPressed: () => setState(
                    () => reference = fetchAtlasReference(
                      eventDoi ?? atlasMapDoi,
                    ),
                  ),
                  child: Text(
                    tr('Crossref дерегін ашу', 'Получить сведения Crossref'),
                  ),
                ),
              ],
            );
          },
        ),
        const Divider(),
        if (AtlasFirebase.local)
          Text(
            tr(
              'Оқу режимі: сынақ тіркелгісі мен жазбалар ноутбуктегі Firebase эмуляторында сақталады.',
              'Учебный режим. Используйте тестовую почту и пароль. Аккаунт и заметки хранятся в эмуляторе Firebase на ноутбуке.',
            ),
          ),
        if (setup == null)
          FilledButton(
            onPressed: () => setState(() => setup = AtlasFirebase.ready()),
            child: Text(tr('Жеке жазбаны ашу', 'Открыть личную заметку')),
          )
        else
          FutureBuilder<void>(
            future: setup,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const LinearProgressIndicator();
              }
              if (snapshot.hasError) {
                return TextButton(
                  onPressed: () =>
                      setState(() => setup = AtlasFirebase.ready()),
                  child: Text(
                    tr(
                      'Firebase қосылмады. Қайталау',
                      'Не удалось подключить Firebase. Повторить',
                    ),
                  ),
                );
              }
              return StreamBuilder<User?>(
                stream: FirebaseAuth.instance.authStateChanges(),
                initialData: FirebaseAuth.instance.currentUser,
                builder: (_, auth) {
                  final user = auth.data;
                  return user == null
                      ? _SignIn(tr: tr)
                      : _Note(
                          key: ValueKey(user.uid),
                          uid: user.uid,
                          eventId: widget.event.id,
                          tr: tr,
                        );
                },
              );
            },
          ),
      ],
    ),
  );
}

typedef _Tr = String Function(String, String);

class _SignIn extends StatefulWidget {
  const _SignIn({required this.tr});
  final _Tr tr;
  @override
  State<_SignIn> createState() => _SignInState();
}

class _SignInState extends State<_SignIn> {
  final email = TextEditingController(), password = TextEditingController();
  final form = GlobalKey<FormState>();
  bool busy = false;
  String error = '';
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit(bool create) async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = '';
    });
    try {
      final auth = FirebaseAuth.instance;
      if (create) {
        await auth.createUserWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      } else {
        await auth.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(
          () => error = switch (e.code) {
            'email-already-in-use' => widget.tr(
              'Бұл пошта тіркелген.',
              'Этот адрес уже зарегистрирован.',
            ),
            'network-request-failed' => widget.tr(
              'Серверге қосылу мүмкін болмады.',
              'Нет связи с сервером.',
            ),
            _ => widget.tr(
              'Пошта мен құпиясөзді тексеріңіз.',
              'Проверьте почту и пароль.',
            ),
          },
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: form,
    child: Column(
      children: [
        TextFormField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email'),
          validator: (v) =>
              RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v?.trim() ?? '')
              ? null
              : widget.tr('Поштаны тексеріңіз', 'Введите адрес почты'),
        ),
        TextFormField(
          controller: password,
          obscureText: true,
          decoration: InputDecoration(
            labelText: widget.tr('Құпиясөз', 'Пароль'),
          ),
          validator: (v) => (v?.length ?? 0) >= 6
              ? null
              : widget.tr('Кемінде 6 таңба', 'Минимум 6 символов'),
        ),
        if (error.isNotEmpty) Text(error),
        if (busy) const LinearProgressIndicator(),
        Wrap(
          children: [
            FilledButton(
              onPressed: busy ? null : () => submit(false),
              child: Text(widget.tr('Кіру', 'Войти')),
            ),
            TextButton(
              onPressed: busy ? null : () => submit(true),
              child: Text(widget.tr('Тіркелу', 'Регистрация')),
            ),
          ],
        ),
      ],
    ),
  );
}

class _Note extends StatefulWidget {
  const _Note({
    super.key,
    required this.uid,
    required this.eventId,
    required this.tr,
  });
  final String uid, eventId;
  final _Tr tr;
  @override
  State<_Note> createState() => _NoteState();
}

class _NoteState extends State<_Note> {
  final editor = TextEditingController();
  bool busy = true, loaded = false;
  String? previous;
  String message = '';
  DocumentReference<Map<String, dynamic>> get record => FirebaseFirestore
      .instance
      .collection('users')
      .doc(widget.uid)
      .collection('notes')
      .doc(widget.eventId);
  @override
  void initState() {
    super.initState();
    read();
  }

  @override
  void dispose() {
    editor.dispose();
    super.dispose();
  }

  Future<void> read() async {
    setState(() {
      busy = true;
      message = '';
    });
    try {
      final snapshot = await record
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 10));
      if (!mounted) return;
      previous = snapshot.data()?['text'] as String?;
      editor.text = previous ?? '';
      loaded = true;
    } catch (_) {
      if (mounted) {
        message = widget.tr(
          'Жазба оқылмады. Қосылымды тексеріңіз.',
          'Не удалось прочитать заметку. Проверьте соединение.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> save(bool remove) async {
    final text = editor.text.trim();
    if (!remove && (text.isEmpty || text.length > 1200)) {
      setState(
        () => message = widget.tr(
          '1–1200 таңба енгізіңіз.',
          'Введите от 1 до 1200 символов.',
        ),
      );
      return;
    }
    setState(() {
      busy = true;
      message = '';
    });
    try {
      final ref = record, expected = previous;
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final current = await tx.get(ref);
        if (current.data()?['text'] != expected) throw StateError('conflict');
        if (remove) {
          tx.delete(ref);
        } else {
          tx.set(ref, {'text': text});
        }
      }, timeout: const Duration(seconds: 12));
      if (!mounted) return;
      previous = remove ? null : text;
      editor.text = previous ?? '';
      message = remove
          ? widget.tr('Жойылды', 'Удалено')
          : widget.tr('Сақталды', 'Сохранено');
    } on StateError {
      if (mounted) {
        loaded = false;
        message = widget.tr(
          'Жазба өзгерді. Қайта ашыңыз.',
          'Заметка изменилась. Загрузите её снова.',
        );
      }
    } catch (_) {
      if (mounted) {
        message = widget.tr(
          'Жазу расталмады. Қосылымды тексеріңіз.',
          'Запись не подтверждена. Проверьте соединение.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(FirebaseAuth.instance.currentUser?.email ?? ''),
      if (loaded)
        TextField(
          controller: editor,
          enabled: !busy,
          maxLength: 1200,
          minLines: 2,
          maxLines: 5,
          decoration: InputDecoration(
            labelText: widget.tr('Оқиға туралы жазба', 'Заметка о событии'),
          ),
        ),
      if (busy) const LinearProgressIndicator(),
      if (message.isNotEmpty) Text(message),
      Wrap(
        children: [
          if (loaded)
            FilledButton(
              onPressed: busy ? null : () => save(false),
              child: Text(widget.tr('Сақтау', 'Сохранить')),
            )
          else
            TextButton(
              onPressed: busy ? null : read,
              child: Text(widget.tr('Қайталау', 'Повторить')),
            ),
          if (loaded && previous != null)
            TextButton(
              onPressed: busy ? null : () => save(true),
              child: Text(widget.tr('Жою', 'Удалить')),
            ),
          TextButton(
            onPressed: busy ? null : () => FirebaseAuth.instance.signOut(),
            child: Text(widget.tr('Шығу', 'Выйти')),
          ),
        ],
      ),
    ],
  );
}
