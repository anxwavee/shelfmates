import 'dart:io';

const _signingImports = 'import java.util.Properties\n'
    'import java.io.FileInputStream\n\n';

const _keystoreBlock = '''
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

''';

const _signingConfigs = '''
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

''';

void main() {
  _patchGradle(File('android/app/build.gradle.kts'));
  _patchManifest(File('android/app/src/main/AndroidManifest.xml'));
}

void _patchGradle(File file) {
  if (!file.existsSync()) _fail('${file.path} not found: run flutter create');
  var text = file.readAsStringSync();
  if (text.contains('keystoreProperties')) {
    stdout.writeln('gradle: signing already set up');
    return;
  }
  text = _signingImports + text;
  text = _replaceOnce(text, '\nandroid {', '\n${_keystoreBlock}android {');
  text = _replaceOnce(
    text,
    '    buildTypes {',
    '$_signingConfigs    buildTypes {',
  );
  text = _replaceOnce(
    text,
    'signingConfig = signingConfigs.getByName("debug")',
    'signingConfig = if (keystorePropertiesFile.exists()) '
        'signingConfigs.getByName("release") '
        'else signingConfigs.getByName("debug")',
  );
  file.writeAsStringSync(text);
  stdout.writeln('gradle: release signing added');
}

void _patchManifest(File file) {
  if (!file.existsSync()) _fail('${file.path} not found: run flutter create');
  var text = file.readAsStringSync();
  if (!text.contains('android.permission.INTERNET')) {
    text = text.replaceFirstMapped(
      RegExp(r'<manifest[^>]*>'),
      (m) => '${m[0]}\n'
          '    <uses-permission android:name="android.permission.INTERNET"/>',
    );
  }
  text = text.replaceFirst(
    'android:label="shelfmates"',
    'android:label="Shelfmates"',
  );
  if (!text.contains('android:scheme="https"')) {
    text = _replaceOnce(
      text,
      '<queries>',
      '<queries>\n'
          '        <intent>\n'
          '            <action android:name="android.intent.action.VIEW"/>\n'
          '            <data android:scheme="https"/>\n'
          '        </intent>',
    );
  }
  file.writeAsStringSync(text);
  stdout.writeln('manifest: INTERNET, label and https query set');
}

String _replaceOnce(String text, String from, String to) {
  if (!text.contains(from)) {
    stderr.writeln('warning: "$from" not found, edit this part by hand');
    return text;
  }
  return text.replaceFirst(from, to);
}

Never _fail(String message) {
  stderr.writeln(message);
  exit(1);
}
