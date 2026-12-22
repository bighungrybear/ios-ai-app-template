# BJJ Drill Sergeant

BJJ Drill Sergeant is an iPhone app that helps you find and do drills and workouts for Brazilian Jiu-Jitsu. It is built from this repository's iOS app template by following `../spec.md` and `../playbook.md`. Exercise pictures and videos come from YouTube and belong to their creators.

## Requirements

- Xcode 26 or later
- iOS 17.6 or later, iPhone only
- An iOS Simulator installed in Xcode (needed for the tests)

## Run

1. Open `BJJDrillSergeant.xcodeproj`.
2. Choose the `BJJDrillSergeant` scheme and an iPhone simulator, then press Run.
3. To run on a real device, choose your own Team and bundle ID in the target's Signing & Capabilities.

## Tests

In Xcode, choose Product > Test. Or run this command from the app's folder, replacing the simulator name if needed:

```
xcodebuild test -project BJJDrillSergeant.xcodeproj -scheme BJJDrillSergeant -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -parallel-testing-enabled NO
```

Unit tests are in `Unit Tests/`. UI tests are in `UI Tests/`. UI tests use the app's real data on that simulator: they add entries to its Log tab and change the profile name.

## Where things are

| Path | What it holds |
|---|---|
| `BJJDrillSergeant/Models/Catalog.swift` | The workouts and exercises |
| `BJJDrillSergeant/Models/AppDataStore.swift` | The user's data |
| `BJJDrillSergeant/Services/` | Saving (`StorageService.swift`), the clock (`AppClock.swift`) and opening videos (`VideoOpenerService.swift`) |
| `BJJDrillSergeant/Coordinator/` | Tabs, navigation and the create-routine flow |
| `BJJDrillSergeant/ViewsAndViewModels/` | One folder per screen; `Shared/` holds common views |
| `BJJDrillSergeant/Core/` | The template's MVVM-C and dependency injection |
| `BJJDrillSergeant/AppRoot/` | Start-up and registration |

On the device, data is saved as JSON files in `Application Support/BJJDrillSergeant/`. See `BJJDrillSergeant/AppRoot/InjectableContainer+Ext.swift`.

## License

MIT License. See `LICENSE`.
