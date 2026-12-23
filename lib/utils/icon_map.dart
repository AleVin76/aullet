import 'package:flutter/material.dart';

/// Map `nomeIcona -> IconData`: traduce il nome salvato nel DB nell'icona.
const Map<String, IconData> iconMap = {
  'local_hospital': Icons.local_hospital,
  'fastfood': Icons.fastfood,
  'checkroom': Icons.checkroom,
  'directions_bus': Icons.directions_bus,
  'directions_car': Icons.directions_car,
  'store': Icons.store,
  'home': Icons.home,
  'clean_hands': Icons.clean_hands,
  'sports_soccer': Icons.sports_soccer,
  'card_giftcard': Icons.card_giftcard,
  'restaurant': Icons.restaurant,
  'movie': Icons.movie,
  // icone extra disponibili per le categorie create dall'utente
  'pets': Icons.pets,
  'school': Icons.school,
  'flight': Icons.flight,
  'phone_iphone': Icons.phone_iphone,
  'local_gas_station': Icons.local_gas_station,
  'shopping_cart': Icons.shopping_cart,
  'savings': Icons.savings,
  'category': Icons.category,
};

/// Restituisce l'icona associata al nome o un'icona di default.
IconData iconFor(String name) => iconMap[name] ?? Icons.category;
