"""Exercise the two local emulators; never connects to a cloud project."""
import json
from urllib.request import Request, urlopen
from urllib.error import HTTPError
from uuid import uuid4

AUTH = "http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:"
DOCS = "http://127.0.0.1:18780/v1/projects/demo-qazaq-atlas/databases/(default)/documents/users/"

def request(url, method, payload=None, token=None, status=200):
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = "Bearer " + token
    data = None if payload is None else json.dumps(payload).encode()
    try:
        with urlopen(Request(url, data, headers, method=method), timeout=15) as r:
            code, raw = r.status, r.read()
    except HTTPError as e:
        code, raw = e.code, e.read()
    if code != status:
        raise RuntimeError(f"Expected HTTP {status}, got {code}")
    return json.loads(raw or b"{}")

def account(op, email, password, status=200):
    return request(AUTH + op + "?key=demo-qazaq-atlas", "POST",
                   {"email": email, "password": password, "returnSecureToken": True}, status=status)

def note(text):
    return {"fields":{"text":{"stringValue":text}}}

def run():
    email = f"atlas-{uuid4().hex}@example.invalid"
    password = uuid4().hex
    owner = account("signUp", email, password)
    account("signInWithPassword", email, password + "x", 400)
    token = account("signInWithPassword", email, password)["idToken"]
    other = account("signUp", f"atlas-{uuid4().hex}@example.invalid", uuid4().hex)["idToken"]
    url = DOCS + owner["localId"] + "/notes/orbulak"
    request(url, "PATCH", note("Алғашқы жазба"), token)
    assert request(url, "GET", token=token)["fields"] == note("Алғашқы жазба")["fields"]
    request(url, "PATCH", note("Түзетілді"), token)
    assert request(url, "GET", token=token)["fields"] == note("Түзетілді")["fields"]
    request(url, "GET", token=other, status=403)
    request(url, "PATCH", note("өзгенің жазбасы"), other, status=403)
    request(url, "DELETE", token=other, status=403)
    request(url, "PATCH", note(""), token, status=403)
    request(url, "DELETE", token=token)
    request(url, "GET", token=token, status=404)
    print("PASS: sign-up, password sign-in, wrong password, note CRUD, ownership rules, validation.")

if __name__ == "__main__":
    run()
