# test_bluetooth

A Flutter demo app — "Переводы рядом" — that discovers nearby users over
**Bluetooth Low Energy** and pre-fills a money transfer to whoever it finds.

This project is **UI only**. Every Bluetooth function now lives in the
`ab_bluetooth` plugin:

> https://gitlab.ad.ab.kg/ab-microservices/bereke-platform/mobile/ab-bluetooth.git

```yaml
dependencies:
  ab_bluetooth:
    git:
      url: https://gitlab.ad.ab.kg/ab-microservices/bereke-platform/mobile/ab-bluetooth.git
      ref: Stage
```

The plugin ships the whole BLE stack — the direct native interop (jnigen on
Android, CoreBluetooth/ffigen on iOS), the Java callback shims, the generated
bindings, the `BleApi` transport and the `BleExchange<T>` peer-discovery
helper. None of that is duplicated here anymore.

## What lives where

| | |
| --- | --- |
| [main.dart](lib/main.dart) | App entry + theme |
| [home_page.dart](lib/transfer/home_page.dart) | Landing screen; hands `AbBluetooth.instance` to the search screen |
| [search_page.dart](lib/transfer/search_page.dart) | Radar UI; drives `BleExchange<UserProfile>` and lists the peers it finds |
| [transfer_page.dart](lib/transfer/transfer_page.dart) | Pre-filled transfer form for the tapped peer |
| [user_profile.dart](lib/transfer/user_profile.dart) | The app payload swapped over BLE (compact JSON) |
| [mock_data.dart](lib/transfer/mock_data.dart) | This device's own demo profile |

The app's only contact with Bluetooth is these few lines in
[search_page.dart](lib/transfer/search_page.dart):

```dart
final _discovery = BleExchange<UserProfile>(
  ble: widget.bleApi,                 // AbBluetooth.instance
  encodeSelf: myProfile.encode,
  decodePeer: UserProfile.tryDecode,
  peerId: (p) => p.id,
  selfId: myProfile.id,
  advertiseName: myProfile.username,
);
_discovery.peers.listen(...);         // peers found so far
_discovery.status.listen(...);        // problems worth showing
await _discovery.start();             // advertises + scans at once
```

`UserProfile` is the app's own type — the plugin carries no domain knowledge and
just moves the bytes the codec above produces.

## Platform setup

`jni` and `objective_c` ship native code as build hooks, so enable native assets
once:

```bash
flutter config --enable-native-assets
```

- **Android** — the Bluetooth permissions come from the plugin's manifest and
  merge in automatically. [AndroidManifest.xml](android/app/src/main/AndroidManifest.xml)
  only overrides the BLE hardware feature to `required="true"`, and
  [MainActivity.kt](android/app/src/main/kotlin/com/example/test_bluetooth/MainActivity.kt)
  is a plain `FlutterActivity` — the plugin wires up the Activity itself.
- **iOS** — the app must declare the usage strings; they are already in
  [Info.plist](ios/Runner/Info.plist)
  (`NSBluetoothAlwaysUsageDescription`, `NSBluetoothPeripheralUsageDescription`).

## Try it (needs two physical devices — BLE has no simulator radio)

1. `flutter run` on two phones (any Android/iOS combination).
2. Grant the Bluetooth prompt; make sure Bluetooth is on.
3. Tap **Найти пользователей** on both. Each phone advertises and scans at the
   same time, so they find each other regardless of who starts first.
4. Tap a discovered user to open the pre-filled transfer screen.

## Notes

- **Physical devices only** — emulators/simulators have no BLE radio.
- Payload size is bounded by the negotiated MTU; `BleExchange` buffers incoming
  fragments until `UserProfile.tryDecode` accepts them.
- Both sides of a link must run the same GATT profile UUIDs (`BleProfile` in the
  plugin).
- For BLE internals, regenerating the bindings, or the transport API, see the
  plugin's own README.
