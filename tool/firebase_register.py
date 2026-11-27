"""Register this app's Android and iOS apps in the Firebase project of the
service account (idempotent) and write the client config files.
Reads FIREBASE_SA_JSON from the environment. Never prints secrets. Only calls
the Firebase Management API: no Firestore access at all."""
import base64, json, os, sys, time
import google.auth.transport.requests
from google.oauth2 import service_account

PKG = os.environ['APP_PACKAGE']
NAME = os.environ.get('APP_NAME', PKG)
info = json.loads(os.environ['FIREBASE_SA_JSON'])
creds = service_account.Credentials.from_service_account_info(
    info, scopes=['https://www.googleapis.com/auth/cloud-platform'])
sess = google.auth.transport.requests.AuthorizedSession(creds)
project = info['project_id']
base = f'https://firebase.googleapis.com/v1beta1/projects/{project}'
print('project:', project)


def call(method, url, **kw):
    r = sess.request(method, url, **kw)
    if r.status_code >= 300:
        print('ERROR', method, url.split('/v1beta1/')[-1], r.status_code, r.text[:400])
        sys.exit(1)
    return r.json() if r.text else {}


def wait(op):
    for _ in range(40):
        if op.get('done'):
            if 'error' in op:
                print('ERROR operation', op['error']); sys.exit(1)
            return op.get('response', {})
        time.sleep(3)
        op = call('GET', f"https://firebase.googleapis.com/v1/{op['name']}")
    print('ERROR operation timeout'); sys.exit(1)


def ensure(kind, key, field):
    apps = call('GET', f'{base}/{kind}Apps').get('apps', [])
    for a in apps:
        if a.get(field) == PKG:
            print(kind, 'exists:', a['appId']); return a['appId'], a['name']
    op = call('POST', f'{base}/{kind}Apps', json={field: PKG, 'displayName': NAME})
    a = wait(op)
    print(kind, 'created:', a.get('appId'))
    return a['appId'], a['name']


def config(name, path):
    c = call('GET', f'https://firebase.googleapis.com/v1beta1/{name}/config')
    data = base64.b64decode(c['configFileContents'])
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, 'wb').write(data)
    print('wrote', path, len(data), 'bytes')


aid, an = ensure('android', 'android', 'packageName')
config(an, 'android/app/google-services.json')
iid, inm = ensure('ios', 'ios', 'bundleId')
config(inm, 'ios/Runner/GoogleService-Info.plist')
