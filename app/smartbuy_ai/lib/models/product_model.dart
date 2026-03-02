class ProductResult {
  final String summary;
  final WinnerData winner;
  final List<ProductData> products;

  ProductResult({required this.summary, required this.winner, required this.products});

  factory ProductResult.fromJson(Map<String, dynamic> j) => ProductResult(
    summary:  j['summary'] ?? '',
    winner:   WinnerData.fromJson(j['winner'] ?? {}),
    products: (j['products'] as List? ?? []).map((p) => ProductData.fromJson(p)).toList(),
  );
}

class WinnerData {
  final String platform, emoji, price, save, title, sub;
  WinnerData({required this.platform, required this.emoji, required this.price,
              required this.save, required this.title, required this.sub});
  factory WinnerData.fromJson(Map<String, dynamic> j) => WinnerData(
    platform: j['platform'] ?? '', emoji: j['emoji'] ?? '🏆',
    price:    j['price']    ?? '', save:  j['save']  ?? '',
    title:    j['title']    ?? '', sub:   j['sub']   ?? '',
  );
}

class ProductData {
  final String platform, emoji, name, variant;
  final String price, original, discount, rating, reviews, delivery, scoreLabel, link;
  final int score;
  final List<String> pros, cons;

  ProductData({
    required this.platform, required this.emoji, required this.name,
    required this.variant,  required this.price,  required this.original,
    required this.discount, required this.rating, required this.reviews,
    required this.delivery, required this.score,  required this.scoreLabel,
    required this.pros,     required this.cons,   required this.link,
  });

  factory ProductData.fromJson(Map<String, dynamic> j) => ProductData(
    platform:   j['platform']   ?? '',
    emoji:      j['emoji']      ?? '🛒',
    name:       j['name']       ?? '',
    variant:    j['variant']    ?? '',
    price:      j['price']      ?? '',
    original:   j['original']   ?? '',
    discount:   j['discount']   ?? '',
    rating:     j['rating']     ?? 'N/A',
    reviews:    j['reviews']    ?? 'N/A',
    delivery:   j['delivery']   ?? '',
    score:      j['score']      ?? 0,
    scoreLabel: j['scoreLabel'] ?? '',
    pros:       List<String>.from(j['pros'] ?? []),
    cons:       List<String>.from(j['cons'] ?? []),
    link:       j['link']       ?? '',
  );
}
