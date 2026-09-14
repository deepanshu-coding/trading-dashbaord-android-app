import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/product.dart';
import 'session_provider.dart';

/// Fetches the product catalog once per app session (public endpoint, no
/// auth, weight-3). Every other provider that needs `contract_value` for a
/// `product_id` reads through this instead of hitting `/v2/products`
/// again — this is the main lever for keeping total API calls low while
/// still supporting a fully detailed dashboard.
final productCatalogProvider = FutureProvider<ProductCatalog>((ref) async {
  final client = ref.read(apiClientProvider);
  final products = <Product>[];
  String? after;

  do {
    final query = <String, String>{
      'contract_types': 'perpetual_futures,futures,call_options,put_options',
      'states': 'live,expired',
      'page_size': '200',
      if (after != null) 'after': after,
    };
    final res = await client.getPublic('/v2/products', query: query) as Map<String, dynamic>;
    final result = (res['result'] as List?) ?? const [];
    products.addAll(result.map((e) => Product.fromJson(e as Map<String, dynamic>)));
    final meta = res['meta'] as Map<String, dynamic>?;
    after = meta?['after'] as String?;
  } while (after != null && after.isNotEmpty && products.length < 4000);

  return ProductCatalog(products);
});
