import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  stdout.writeln('FCM Test Push Sender');

  String defaultToken = '';
  if (args.isNotEmpty) {
    defaultToken = args[0];
  }

  stdout.write(
    'Device token${defaultToken.isNotEmpty ? ' (press enter to use default)' : ''}: ',
  );
  final tokenInput = stdin.readLineSync();
  final deviceToken = (tokenInput == null || tokenInput.trim().isEmpty)
      ? (defaultToken.isNotEmpty ? defaultToken : '')
      : tokenInput.trim();

  if (deviceToken.isEmpty) {
    stderr.writeln('No device token provided. Exiting.');
    exit(2);
  }

  stdout.write('FCM Server key (paste): ');
  final keyInput = stdin.readLineSync();
  final serverKey = keyInput?.trim() ?? '';

  if (serverKey.isEmpty) {
    stderr.writeln('No server key provided. Exiting.');
    exit(3);
  }

  stdout.write('Notification title [Test]: ');
  final titleInput = stdin.readLineSync();
  final title = (titleInput == null || titleInput.trim().isEmpty)
      ? 'Test'
      : titleInput.trim();

  stdout.write('Notification body [Hello from local sender]: ');
  final bodyInput = stdin.readLineSync();
  final body = (bodyInput == null || bodyInput.trim().isEmpty)
      ? 'Hello from local sender'
      : bodyInput.trim();

  final payload = {
    'to': deviceToken,
    'priority': 'high',
    'notification': {'title': title, 'body': body},
    'data': {'actionUrl': '/messages', 'type': 'message'},
  };

  final uri = Uri.parse('https://fcm.googleapis.com/fcm/send');
  final client = HttpClient();

  try {
    final req = await client.postUrl(uri);
    req.headers.set('Content-Type', 'application/json');
    req.headers.set('Authorization', 'key=$serverKey');
    req.add(utf8.encode(json.encode(payload)));

    final resp = await req.close();
    final respBody = await resp.transform(utf8.decoder).join();

    stdout.writeln('Response status: ${resp.statusCode}');
    stdout.writeln('Response body: $respBody');

    if (resp.statusCode == 200) {
      stdout.writeln('Push sent — check your device.');
    } else {
      stderr.writeln('Failed to send push.');
    }
  } catch (e) {
    stderr.writeln('Error sending push: $e');
  } finally {
    client.close(force: true);
  }
}
