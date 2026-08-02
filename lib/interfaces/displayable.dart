/// Interface explicite pour tout objet affichable et sérialisable en JSON.
///
/// Toute classe implémentant [Displayable] garantit :
/// - une représentation textuelle formatée via [formattedDisplay]
/// - une sérialisation JSON via [toJson]
abstract interface class Displayable {
  /// Retourne une représentation formatée de l'objet pour l'affichage CLI.
  String get formattedDisplay;

  /// Sérialise l'objet en une Map JSON.
  Map<String, dynamic> toJson();
}
