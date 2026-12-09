import 'package:flutter/material.dart';
import 'package:phum_kasikors/widgets/common/pk_widgets.dart';

/// PkProductCard - compatibility wrapper for PKProductCard
class PkProductCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String? subtitle;
  final String price;
  final String? unit;
  final String? farmName;
  final double? rating;
  final bool isFavorite;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onAddToCart;

  const PkProductCard({
    super.key,
    required this.imageUrl,
    required this.title,
    this.subtitle,
    required this.price,
    this.unit,
    this.farmName,
    this.rating,
    this.isFavorite = false,
    this.onTap,
    this.onFavoriteToggle,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return PKProductCard.fromStringPrice(
      imageUrl: imageUrl,
      title: title,
      subtitle: subtitle,
      price: price,
      unit: unit,
      farmName: farmName,
      rating: rating,
      isFavorite: isFavorite,
      onTap: onTap,
      onFavoriteToggle: onFavoriteToggle,
      onAddToCart: onAddToCart,
    );
  }
}

/// PkFarmCard - compatibility wrapper for PKFarmCard
class PkFarmCard extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String? location;
  final String? description;
  final double? rating;
  final int? productCount;
  final VoidCallback? onTap;

  const PkFarmCard({
    super.key,
    required this.imageUrl,
    required this.name,
    this.location,
    this.description,
    this.rating,
    this.productCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PKFarmCard(
      imageUrl: imageUrl,
      name: name,
      location: location,
      description: description,
      rating: rating,
      productCount: productCount,
      onTap: onTap,
    );
  }
}
