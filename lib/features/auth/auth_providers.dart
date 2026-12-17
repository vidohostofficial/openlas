import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlas/features/auth/data/supabase_auth_repository.dart';
import 'package:openlas/features/auth/domain/auth_repository.dart';
import 'package:openlas/features/auth/domain/auth_user.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

/// Real implementation. Tests replace this with a fake.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository(Supabase.instance.client);
});

/// The signed-in user (null = signed out). Updates live.
final currentUserProvider = StreamProvider<AuthUser?>((ref) async* {
  final repository = ref.watch(authRepositoryProvider);
  yield repository.currentUser;
  yield* repository.authStateChanges();
});
