# API Notes — please verify against a live response

This app was built against Delta Exchange's published India (mainnet)
REST API docs (`https://docs.delta.exchange`) and their reference Python
client's field conventions. The **authentication scheme, base URL, and
endpoint paths** below are confirmed against the docs directly:

- Base URL: `https://api.india.delta.exchange`
- Signature: `hex(HMAC_SHA256(secret, method + timestamp + requestPath + queryString + body))`
- Headers: `api-key`, `signature`, `timestamp` (unix seconds)
- `GET /v2/wallet/balances` — auth required
- `GET /v2/positions/margined` — auth required
- `GET /v2/fills` — auth required, paginated (`page_size`, cursor `after`)
- `GET /v2/orders/history` — auth required, paginated
- `GET /v2/products` — public, paginated

What is **not** independently confirmed against a live account response —
because that requires an actual API key, which this build environment
does not have — is the *exact* set of JSON field names inside each
result object. The fields used below are the standard/documented ones,
but exchanges occasionally rename or add fields. Every model does
defensive parsing (`lib/core/models/parsing.dart`): unknown/missing
numeric fields fall back to `0` rather than crashing, so a rename shows
up as a wrong-looking number, not a broken screen.

## How to verify (5 minutes, once you have a key)

```bash
# Wallet balances
curl -s https://api.india.delta.exchange/v2/wallet/balances \
  -H "api-key: $KEY" -H "timestamp: $TS" -H "signature: $SIG" | jq .

# Positions
curl -s https://api.india.delta.exchange/v2/positions/margined \
  -H "api-key: $KEY" -H "timestamp: $TS" -H "signature: $SIG" | jq .

# Fills
curl -s "https://api.india.delta.exchange/v2/fills?page_size=5" \
  -H "api-key: $KEY" -H "timestamp: $TS" -H "signature: $SIG" | jq .
```

(Generate `$TS`/`$SIG` however you like — a one-off Python/Node script
using the same HMAC recipe as `lib/core/network/delta_api_client.dart`
works fine.)

Compare the field names in the response against the tables below. If
anything differs, edit only the corresponding `fromJson` factory — no
other file needs to change.

### `WalletBalance` (`lib/core/models/wallet_balance.dart`)
| Field used | Assumed JSON key |
|---|---|
| assetId | `asset_id` |
| assetSymbol | `asset_symbol` |
| balance | `balance` |
| availableBalance | `available_balance` |
| orderMargin | `order_margin` |
| positionMargin | `position_margin` |
| unrealizedPnl | `unrealized_pnl` |

### `Position` (`lib/core/models/position.dart`)
| Field used | Assumed JSON key |
|---|---|
| productId | `product_id` |
| productSymbol | `product_symbol` |
| size | `size` (signed: +long / -short) |
| entryPrice | `entry_price` |
| markPrice | `mark_price` |
| liquidationPrice | `liquidation_price` |
| margin | `margin` |
| realizedPnl | `realized_pnl` |
| realizedFunding | `realized_funding` |

### `Fill` (`lib/core/models/fill.dart`)
| Field used | Assumed JSON key |
|---|---|
| id | `id` |
| productId | `product_id` |
| productSymbol | `product_symbol` |
| side | `side` (`buy`/`sell`) |
| size | `size` |
| price | `price` |
| commission | `commission` |
| role | `role` (`maker`/`taker`) |
| orderType | `order_type` |
| orderId | `order_id` |
| createdAt | `created_at` |

### `Product` (`lib/core/models/product.dart`)
| Field used | Assumed JSON key |
|---|---|
| id | `id` |
| symbol | `symbol` |
| contractType | `contract_type` |
| contractValue | `contract_value` |
| tickSize | `tick_size` |
| quotingAsset | `quoting_asset.symbol` |
| settlingAsset | `settling_asset.symbol` |

## Why this matters most for `contract_value`

`contract_value` is used to convert a position's raw contract count into
underlying-asset-equivalent size for the unrealized-PnL calculation
(`Position.unrealizedPnl()`) and for the FIFO engine's realized-PnL math.
If your instruments are vanilla linear perpetuals (e.g. BTCUSD, ETHUSD),
the default fallback of `1` is very likely already correct, since Delta's
linear contracts are typically sized in the underlying asset directly —
but do confirm against `/v2/products` for whichever symbols you actually
trade.
