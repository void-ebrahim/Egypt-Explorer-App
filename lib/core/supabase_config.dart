/// Connection details of the Supabase backend (project "egypt-explorer-final").
///
/// The publishable key is PUBLIC by design: it can only do what the
/// Row Level Security policies in the database allow
/// (every user can read places, but only read/write HIS OWN favorites, trips...).
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = 'https://ulnreozppjjafitcrmwc.supabase.co';

  static const String publishableKey =
      'sb_publishable_SrUNMOtarJwEaTJg9q46wg_jwd_RxnV';
}
