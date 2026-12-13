
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gadgetku_2010/pages/home_page.dart';
import 'package:gadgetku_2010/pages/login_page.dart';
import 'package:gadgetku_2010/providers/favorite_provider.dart';
import 'package:gadgetku_2010/services/auth_service.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final StreamSubscription<User?> _authSubscription;

  @override
  void initState() {
    super.initState();

    // Memantau perubahan status autentikasi Firebase.
    _authSubscription = AuthService().authStateChanges.listen((user) {
      if (!mounted) return;

      // Memuat favorit sesuai akun yang sedang login.
      context.read<FavoriteProvider>().changeUser(user?.uid);
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        // Menunggu Firebase memeriksa status login.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Center(
              child: Image.asset(
                'assets/images/logo_gadgetku.png',
                width: 150,
                height: 150,
                fit: BoxFit.contain,
              ),
            ),
          );
        }

        // Jika pengguna belum login.
        if (!snapshot.hasData) {
          return const LoginPage();
        }

        // Jika pengguna sudah login.
        final user = snapshot.data!;

        return HomePage(
          key: ValueKey('${user.uid}_${user.displayName ?? ''}'),
          userEmail: user.email ?? '',
        );
      },
    );
  }
}
