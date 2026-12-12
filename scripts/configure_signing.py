"""Configure signing only when all repository secrets are provided."""
import os, base64, pathlib
keys=['NAINOM_KEYSTORE_BASE64','NAINOM_STORE_PASSWORD','NAINOM_KEY_ALIAS','NAINOM_KEY_PASSWORD']
values=[os.environ.get(k,'') for k in keys]
if not any(values):
    print('No production key configured; generated development signing remains in effect.')
    raise SystemExit(0)
if not all(values):
    raise SystemExit('Incomplete production signing secrets')
# CI job only. Never commit the key or password values.
p=pathlib.Path(os.environ['RUNNER_TEMP'])/'nainom-release.jks'
p.write_bytes(base64.b64decode(values[0],validate=True))
p.chmod(0o600)
# Gradle reads secrets from the process environment; write no password file.
g=pathlib.Path('android/app/build.gradle.kts')
s=g.read_text()
anchor='android {'
assert anchor in s
s=s.replace(anchor,anchor+'''
    signingConfigs {
        create("production") {
            storeFile = file(System.getenv("RUNNER_TEMP") + "/nainom-release.jks")
            storePassword = System.getenv("NAINOM_STORE_PASSWORD")
            keyAlias = System.getenv("NAINOM_KEY_ALIAS")
            keyPassword = System.getenv("NAINOM_KEY_PASSWORD")
        }
    }
''',1)
old='signingConfig = signingConfigs.getByName("debug")'
assert old in s
g.write_text(s.replace(old,'signingConfig = signingConfigs.getByName("production")',1))
print('Production signing configured; credentials not printed.')
