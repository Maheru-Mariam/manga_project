import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../main.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;

    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = auth.currentSession;

        //  Only verified + logged-in users reach MainPage
        if (session != null && session.user.emailConfirmedAt != null) {
          return const MainPage();
        }

        //Everyone else stays on login
        return const LoginScreen();
      },
    );
  }
}
