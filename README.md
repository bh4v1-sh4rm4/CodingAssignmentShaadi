# AssignmentShaadiCom

A SwiftUI-based match profile browser built with an **offline-first architecture**. Users can browse profiles fetched from a remote API, accept or decline matches, and have their decisions persist across sessions — even without an internet connection.

---

## How It Works

1. **Launch** — The app loads cached profiles from Core Data instantly, then fetches fresh data from the API in the background.
2. **Browse** — Profiles are displayed as cards with a profile image, name, company, city, and contact details.
3. **Accept / Decline** — Tap the action buttons on any card. A snackbar confirms the action, and the card updates to show a status badge.
4. **Offline Support** — All accept/decline decisions are stored locally in Core Data. When the device goes offline, an informational banner appears and cached data remains fully usable. The app auto-syncs when connectivity is restored.
5. **Pull to Refresh** — Manually trigger a data refresh at any time.

---

## Architecture — MVVM

The project follows the **Model-View-ViewModel** pattern with a clear separation of concerns:

```
App/                → Entry point (AssignmentShaadiComApp)
Model/              → Data layer (DTOs, enums, Core Data schema)
  CoreData/         → Persistence controller & .xcdatamodeld
View/               → SwiftUI views (ContentView, MatchCardView, etc.)
ViewModel/          → MatchListViewModel (bridges Model ↔ View)
Service/            → Networking, repository, connectivity monitoring
Resources/          → Asset catalog
```

### Data Flow

```
API (JSONPlaceholder)
        ↓
   APIService          ← async/await network call
        ↓
MatchProfileRepository ← upserts into Core Data, preserves user decisions
        ↓
MatchListViewModel     ← loads from Core Data, exposes @Published properties
        ↓
   SwiftUI Views       ← observe ViewModel, re-render on change
```

---

## Key Technologies & Concepts

| Area | Technology |
|---|---|
| UI Framework | SwiftUI |
| Architecture | MVVM |
| Persistence | Core Data (NSPersistentContainer) |
| Networking | URLSession + async/await |
| Connectivity | NWPathMonitor (Network framework) |
| Concurrency | Swift Structured Concurrency (Task, AsyncStream) |
| API | [JSONPlaceholder /users](https://jsonplaceholder.typicode.com/users) |

### Offline-First Strategy

- On every load, **Core Data is read first** so the UI is never empty on subsequent launches.
- API data is synced using an **upsert strategy** — existing profiles are updated but `matchStatus` (accept/decline) is preserved.
- `NetworkMonitor` observes connectivity via `NWPathMonitor` and exposes an `AsyncStream<Bool>` that the ViewModel consumes to **auto-sync on reconnect**.

### Core Data Sync (Upsert)

- Fetches all existing profiles and indexes them by ID for O(1) lookup.
- For each API response: if the profile exists, update all fields **except** `matchStatus`; if new, insert with `matchStatus = .pending`.
- Uses `NSMergeByPropertyObjectTrumpMergePolicy` so in-memory changes win over store conflicts.

---

## Running the Project

- **Xcode**: 16.0+
- **iOS Deployment Target**: 17.0+
- **No third-party dependencies** — uses only Apple frameworks.

Open `AssignmentShaadiCom.xcodeproj` in Xcode and run on a simulator or device.

---

## AI Agents / LLM Leveraged

This project was developed with the assistance of **Claude Code** (Anthropic's AI coding agent) and other AI tools. Specific areas where AI was leveraged:

1. **Code Documentation** — AI-generated comments were added throughout the project to explain architectural decisions, design patterns, and the reasoning behind key implementation choices. These were then reviewed and trimmed to keep only the meaningful ones.

2. **Network Layer** — The complete networking stack (`APIService`, `APIEndpoint`, `APIError`) was developed with AI assistance, including the async/await URLSession integration, HTTP response validation, and JSON decoding with typed error handling.

3. **Core Data Implementation** — AI assisted in setting up the full Core Data stack including the persistence controller, the upsert-based sync strategy in `MatchProfileRepository` that preserves user decisions across API refreshes, and the merge policy configuration for handling conflicts.

4. **Project Structure** — AI helped reorganize the codebase into a clean MVVM folder hierarchy (`App/`, `Model/`, `View/`, `ViewModel/`, `Service/`, `Resources/`) for better separation of concerns.

5. **UI Components** — SwiftUI views including the match card design, profile avatar with deterministic gradients, snackbar notifications, error/offline banners, and status badges were built with AI collaboration.
