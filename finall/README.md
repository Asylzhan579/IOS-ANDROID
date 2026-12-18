# STRIDE

STRIDE is a Flutter sneaker store for iOS and Android. Browse sneakers, compare photos, choose a size and place a demo order. Checkout saves the order on your device. It never charges a payment or sends an order to a retailer.

## Run locally

Use a Flutter SDK that includes Dart 3.13.2 or a compatible later 3.x version. Start an Android emulator, connect a phone or open the iOS Simulator on a Mac with Xcode.

```sh
open -a Simulator
```

From the folder containing `pubspec.yaml`, run the following commands. If Flutter lists several devices, select the one you started.

```sh
flutter pub get
flutter run
```

## Try the shopping flow

1. Search for a sneaker, open its photo gallery and add it to favorites.
2. Copy a product link such as `narxoz://store/product/88`. Open it on a device with STRIDE installed to return to that product.
3. Choose a size and add the pair to your cart. Check that the cart badge updates.
4. Switch to dark mode, close the app completely and reopen it. Check the theme, favorites and cart.
5. Use fictional contact details at checkout. The order should appear in your history and the cart should be empty.

## How it works

- [main.dart](lib/main.dart) loads preferences and registers the providers that share state across screens.
- [The catalog service](lib/services/catalog.dart) fetches sneakers from [DummyJSON](https://dummyjson.com/products/category/mens-shoes) over HTTP. [Product.fromJson](lib/models/product.dart) converts each response item into a Dart object.
- [Store](lib/providers/store.dart) caches the online catalog and adds 35 models from [collection.json](assets/collection.json). If the request fails, the app offers a retry and uses cached products or [shoes.json](assets/shoes.json).
- [Providers](lib/providers/) use ChangeNotifier to update the [screens](lib/screens/) and [reusable widgets](lib/widgets/). SharedPreferences stores the cart, favorites, theme and order summaries. The app saves contact details and addresses separately with flutter_secure_storage.

## Demo data

The additional collection uses product names, images and prices from [Shop Nice Kicks](https://shopnicekicks.com/collections/recent-launch) for educational purposes. Sizes are simulated. Prices use a fixed conversion of 500 KZT per USD.

## Checks

```sh
flutter analyze
flutter test
```
