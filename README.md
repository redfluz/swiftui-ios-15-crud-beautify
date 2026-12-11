# SwiftUI CRUD (SQLite)

A small SwiftUI CRUD sample, upgraded from the original 2021 iOS 15 version.

Originally based on [Swift UI Crud in 2021](https://www.youtube.com/watch?v=rwU-omnV9Vo).
This version removes the PHP server and stores everything locally.

## What changed from the 2021 version

- **No server.** The old `http://localhost/php_tutorial/api.php` calls are gone.
- **SQLite** (via the built-in `SQLite3` module, no dependencies) stores the data in
  `crud.sqlite` inside the app's Application Support directory.
- `NavigationStack` + value-based `navigationDestination` instead of `NavigationView` and
  tag/selection navigation.
- `@Observable` `PersonStore` instead of networking code inside the views.
- `#Preview` macro with an in-memory store.

## Requirements

- Xcode 27+ with an iOS simulator runtime installed
- iOS 17+ deployment target (uses `@Observable`)

## How to run

1. Open `crud.xcodeproj` in Xcode.
2. Pick an iPhone simulator as the destination.
3. Press **⌘R**.

No server, no localhost setup. Data lives in the app's own SQLite file, so it persists
between launches; delete the app from the simulator to reset it.

### Running on a real iPhone

Works with a free Apple ID, no App Store needed:

1. Xcode → Settings → Accounts → add your Apple ID.
2. Target **crud** → Signing & Capabilities → Team: your `(Personal Team)`,
   unique bundle identifier.
3. Enable Developer Mode on the phone and trust the developer certificate.

Note: a free account signs for **7 days** only. Re-run from Xcode to renew, or use a paid
Developer Program account for 1-year profiles.

## Structure

| File | Purpose |
| --- | --- |
| `crud.xcodeproj` | Xcode project (iOS app target) |
| `crudApp.swift` | App entry, owns the store, root `NavigationStack` |
| `Person.swift` | Model (`id`, `name`, `age`) |
| `PersonStore.swift` | `@Observable` store + SQLite CRUD |
| `ListView.swift` | List, search, swipe-to-delete |
| `FormView.swift` | Create / edit form |
