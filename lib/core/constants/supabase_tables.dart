/// أسماء الجداول والـ Views في Supabase في مكان واحد،
/// عشان لو الاسم اتغير نغيّره هنا بس ومش نلف على الكود كله.
class SupabaseTables {
  SupabaseTables._();

  static const String venues = 'venues';
  static const String venuePhotos = 'venue_photos';
  static const String reviews = 'reviews';
  static const String venueSuggestions = 'venue_suggestions';
  static const String users = 'users';
  static const String studySessions = 'study_sessions';


  /// الـ View بتاع متوسطات التقييمات.
  /// لو الاسم في الداتابيز مختلف، غيّره هنا وبس.
  static const String scoresView = 'gawwak_scores_view';
}