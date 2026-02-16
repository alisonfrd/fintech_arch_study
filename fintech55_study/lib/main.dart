import 'package:fintech55_study/app/app_bootstrap.dart';
import 'package:fintech55_study/app/dependencies.dart';
import 'package:fintech55_study/app/fintech_app.dart';
import 'package:fintech55_study/firebase_options.dart';

import 'package:provider/provider.dart';

Future<void> main() async {
  await bootstrap(
    firebaseOptions: DefaultFirebaseOptions.currentPlatform,
    app: MultiProvider(providers: buildProviders(), child: const FintechApp()),
  );
}
