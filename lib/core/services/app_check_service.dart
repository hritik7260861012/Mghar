/// App Check foundation.
///
/// Supabase does not use Firebase App Check. The free-tier deployment relies on
/// Row Level Security, SECURITY DEFINER RPCs and Storage policies instead, so
/// this service is a documented no-op.
class AppCheckActivation {
  const AppCheckActivation({required this.activated, this.note});

  final bool activated;
  final String? note;
}

class AppCheckService {
  const AppCheckService();

  Future<AppCheckActivation> activate() async {
    return const AppCheckActivation(
      activated: false,
      note: 'Not applicable on Supabase; protected by RLS and RPCs',
    );
  }
}
