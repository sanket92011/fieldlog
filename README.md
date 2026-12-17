# FieldLog

FieldLog is a Flutter visit journal for field agents. Record a shop, outcome and optional notes without connectivity. Today's dashboard shows local-time visits, counts, status filters and per-visit retries. The queue count and Sync All cover every date.

## Run

Use Flutter stable (developed with Flutter 3.47.9 and Dart 3.13.7), an Android SDK with accepted licenses and a running Android emulator or connected device. For iOS configure Xcode and your own signing team. Run `flutter doctor` and `flutter pub get` from the project setup environment.

With one mobile device connected, from this directory run

```sh
flutter run
```

## Try the offline flow

1. Tap Online to go offline. Add three visits. Each should appear immediately as pending.
2. Tap Offline to reconnect. The simulator takes 800 ms per request and rejects every third first attempt in a process. Tap Retry on the failed card. The successful rows will be skipped by Sync All.
3. Save another visit offline and restart the app. On startup the simulator defaults to online and resumes pending work. Check that the visit remains listed.

## Design

Flutter Material 3 provides the interface. Riverpod exposes the visit controller and manages its lifetime. The feature lives under lib/features/visits. Domain holds the immutable entity and repository interface. Data maps SQLite rows, implements that interface and coordinates uploads. Presentation owns controls, feedback and local-day refresh. Core contains database setup and a simulated network switch. Dependencies include sqflite, path, uuid and intl.

SQLite is authoritative. A single insert commits a UUID and visit details with a pending default before any upload. Local midnight boundaries select today's UTC epoch timestamps. The dashboard refreshes on writes, resume, midnight and pull-down.

The sync service accepts an injected upload function. It locks individual IDs in memory and checks pending status transactionally before sending. A batch runs sequentially. Only confirmation records synced status and timestamp. Errors preserve the row, record the last error and increment its failure count. A successful retry clears the error and retains failure history. Interrupted requests remain pending. The simulator deduplicates confirmed UUIDs in memory.

## Checks

```sh
flutter analyze
flutter test
```

The tests use temporary SQLite files via sqflite_common_ffi, injected upload functions and Flutter widget tests. They cover reopen, failure metadata, retry, duplicate suppression, partial batch failure and required fields.

## Limitations and next step

Connectivity and remote acknowledgements are simulated. The switch and fake server reset on restart. The queue runs in the foreground only. Previous days are included in bulk sync but have no history screen. Uninstalling clears local data.

The next improvement would be a durable idempotent upload endpoint keyed by visit UUID, so a crash between server acceptance and local confirmation cannot duplicate a remote record.
