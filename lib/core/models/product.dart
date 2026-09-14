import 'parsing.dart';

/// Maps `GET /v2/products` result entries. Public, unauthenticated,
/// cacheable — fetched once per session (or once per day) so that every
/// other screen can resolve `product_id -> symbol / contract_value /
/// quoting asset` without re-fetching per position or per fill.
class Product {
  final int id;
  final String symbol;
  final String contractType;
  final double contractValue;
  final double tickSize;
  final String quotingAsset;
  final String settlingAsset;
  final String underlyingAsset;

  const Product({
    required this.id,
    required this.symbol,
    required this.contractType,
    required this.contractValue,
    required this.tickSize,
    required this.quotingAsset,
    required this.settlingAsset,
    required this.underlyingAsset,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: asInt(j['id']),
        symbol: asString(j['symbol']),
        contractType: asString(j['contract_type']),
        contractValue: asDouble(j['contract_value'], 1),
        tickSize: asDouble(j['tick_size']),
        quotingAsset: asString(j['quoting_asset']?['symbol'], 'USD'),
        settlingAsset: asString(j['settling_asset']?['symbol'], 'USD'),
        underlyingAsset: asString(j['underlying_asset']?['symbol'], ''),
      );
}

/// Simple in-memory lookup built from the product catalog, keyed by
/// product id, so downstream calculators never need to re-scan a list.
class ProductCatalog {
  final Map<int, Product> _byId;

  ProductCatalog(List<Product> products) : _byId = {for (final p in products) p.id: p};

  Product? byId(int id) => _byId[id];

  double contractValueOf(int id) => _byId[id]?.contractValue ?? 1;
}
