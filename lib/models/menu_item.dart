class MenuItem {
  final int id;
  final String name;
  final String category;
  final double price;
  final String? image; // asset path, e.g. assets/images/chicken_adobo.jpg

  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.image,
  });
}