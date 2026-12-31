import 'dart:io';
import 'package:serverpod/serverpod.dart';
import 'src/generated/endpoints.dart';
import 'src/generated/protocol.dart';

/// Entry point for the SplitSmart Serverpod backend + hosted Flutter Web app.
void run(List<String> args) async {
  final pod = Serverpod(
    args,
    Protocol(),
    Endpoints(),
  );

  // Serve the compiled Flutter Web app at the root web URL
  // (https://splitsmart.serverpod.space/ in production, http://localhost:8082/ locally).
  final webAppDir = Directory('web/app');
  final webAppIndex = File('web/app/index.html');
  if (webAppDir.existsSync() && webAppIndex.existsSync()) {
    pod.webServer.addRoute(
      SpaRoute(
        webAppDir,
        fallback: webAppIndex,
      ),
    );
  }

  await pod.start();
}
