class PlaceSuggestion {
  const PlaceSuggestion({
    required this.placeId,
    required this.primaryText,
    required this.secondaryText,
    required this.fullText,
  });

  final String placeId;
  final String primaryText;
  final String secondaryText;
  final String fullText;

  factory PlaceSuggestion.fromJson(Map<String, dynamic> json) {
    return PlaceSuggestion(
      placeId: json['place_id']?.toString() ?? '',
      primaryText: json['primary_text']?.toString() ?? '',
      secondaryText: json['secondary_text']?.toString() ?? '',
      fullText: json['text']?.toString() ?? '',
    );
  }
}
