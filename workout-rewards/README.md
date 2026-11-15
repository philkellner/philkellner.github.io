# Workout Rewards

iPhone app (SwiftUI, iOS 17+) that rewards 20+ minute workouts (Apple Fitness via HealthKit) and drum practice (logged in-app; Melodics has no public API).

## Reward rules (`RewardRules.standard`)

| Rule | Value |
|---|---|
| Qualifying session | 20+ minutes |
| Base | $6 per session, first 4 per category per week |
| Weekly bonus | $10 per category on hitting 4 in a week (lands on the 4th session's date) |
| Max per week | 2 × (4×$6 + $10) = $68 |
| Max per month | ~$294.67 at 8 sessions/week, hard cap $300 |

Weeks start Monday. Unspent balance does not roll over. Tweak numbers in `Sources/RewardsCore/RewardRules.swift`.

## Layout

- `Sources/RewardsCore` – pure Swift reward logic (no UI/HealthKit), unit tested: `swift test`
- `App/` – SwiftUI app: HealthKit reader, SwiftData storage (drum sessions, spend ledger), 4 tabs (Week, Month, Drums, Rewards)
- `project.yml` – XcodeGen spec

## Run it (needs a Mac with Xcode 15+)

```sh
brew install xcodegen
xcodegen generate
open WorkoutRewards.xcodeproj
```

Set your Team and bundle ID in Xcode, run on a physical iPhone (HealthKit data isn't available in the simulator), and grant Health access. A free Apple ID works, but builds expire after 7 days; a $99/yr developer account gives you TestFlight.

## Not in v1

- Backend: none needed. Add one later for push reminders, a web dashboard or accountability sharing.
- iCloud sync: needs a paid developer account (CloudKit); SwiftData models are simple, so it's a small change.
- Auto-import from Melodics: no API. Idea: an iOS Shortcut automation on closing Melodics that opens the app's Drums tab.
