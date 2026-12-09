/// Connection details of the Supabase backend (project "egypt-explorer").
///
/// The publishable key is PUBLIC by design: it can only do what the
/// Row Level Security policies in the database allow
/// (every user can read places, but only read/write HIS OWN favorites, trips...).
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = 'https://bgmlweshygytvuvsclqe.supabase.co';

  static const String publishableKey = 'sb_publishable_Agq_WYUgOproBsf76acpbQ_yBrj7or2';
}
