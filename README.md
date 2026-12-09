# Yumemi iOS training, in SwiftUI

This repo is a personal walkthrough of the [Yumemi iOS training](https://github.com/ymm-oss/ios-training). The product is the same weather app. The implementation follows [How I Architect SwiftUI Apps for Swift Concurrency](https://www.swiftyplace.com/blog/swiftui-architecture-swift-concurrency) by Karin Prater.

The original sessions teach UIKit, Auto Layout, `NotificationCenter`, delegates, and completion handlers. Here, each session keeps that session's user-visible outcome and uses SwiftUI, MVVM-C, and structured concurrency. A mismatch with the named technology is expected. When a session names a legacy mechanism, use the replacement in the session map.

The user reads each original session and may skip a topic. Implement only the session the user names. If the user says to skip a session, leave the app unchanged and stop.

## How to work a session

1. Read this README and the original session doc linked below.
2. Implement that session's visible outcome with the architecture in this README.
3. Stop. Leave the next session for a later request.
4. Commit only when the user asks.

Leave the training repo's `Example/` unread and uncopied. It is the UIKit solution. Do not vendor the training docs or images into this repo. Open the upstream screenshots from the links when a session says to match them.

There is no Xcode project until the first session that needs one. That session creates the app using the settings below, then implements the session.

## Architecture

Isolation follows the state a type holds. The article's cheat sheet is the short form of these rules: [My Cheat Sheet](https://www.swiftyplace.com/blog/swiftui-architecture-swift-concurrency#my-cheat-sheet).

| State | Layer | Isolation |
| --- | --- | --- |
| UI state | View, view model, coordinator | `@MainActor` |
| Shared mutable state the UI never reads | Its own type | `actor` |
| No state | Service | `nonisolated` struct; `@concurrent` for heavy or blocking work |
| Data passed between layers | Model | `Sendable` value type |

```mermaid
flowchart LR
  view[SwiftUIView]
  coordinator[AppCoordinator]
  viewModel[ViewModel]
  service[WeatherService]
  api[YumemiWeather]
  view -->|"button or task"| viewModel
  view -->|"navigation intent"| coordinator
  coordinator -->|"creates and injects"| viewModel
  viewModel -->|"await Sendable value"| service
  service -->|"JSON string off the main actor"| api
```

### Views

Use SwiftUI. A view reads view-model properties and calls view-model methods from buttons and `.task`. Navigation goes through coordinator methods. Fetching, decoding, and changing the navigation path stay out of the view.

### Coordinator

`AppCoordinator` is `@MainActor` and `@Observable`, with an explicit `@MainActor`. It owns which screen is root and the `NavigationStack` path. It creates view models and injects the service.

Views call coordinator methods such as `showWeather()`, `closeWeather()`, and `openDetail(_:)`. The root view owns `NavigationStack` and `navigationDestination` and reads the coordinator. That stack is the stand-in for `UINavigationController`.

### View models

A view model is `@MainActor` and `@Observable`, with an explicit `@MainActor` even when default Main Actor isolation is on. It owns UI state only: the weather, the temperatures, `isLoading`, and `errorMessage`.

A method the UI calls `await`s the service and assigns the result to UI state. That assignment is the one crossing point. Heavy work goes in a `@concurrent` function that takes its inputs as parameters and returns a value. That function does not touch view-model state. When a view model collects many of those functions, move the work into a service.

A reload flag is UI state, so it stays on the view model. Add an actor only when shared mutable state exists that no view reads. This app does not need a token store.

### Services

`WeatherService` is a `nonisolated` protocol that requires `Sendable`. The live implementation is a `nonisolated` struct. It is the only type that calls `YumemiWeather`. It calls the static methods and does not store a `YumemiWeather` instance.

Blocking or heavy work runs in a `@concurrent` method, including JSON encode and decode and `syncFetchWeather`, so the work leaves the main actor.

The same service grows in place as sessions change the API. Keep a single client. The view model has no delegate and no completion handler.

API order as the sessions arrive:

1. `fetchWeatherCondition()`
2. `fetchWeatherCondition(at:)`
3. `fetchWeather(_:)`
4. `syncFetchWeather(_:)`
5. `asyncFetchWeather(_:)`
6. `asyncFetchWeatherList(_:)`

`YumemiWeather` speaks JSON strings. The service encodes the request and decodes the response. The view model never sees a JSON string or the `YumemiWeather` type.

### Models

Weather data the UI only displays is a `nonisolated` `Sendable` struct stored on the view model.

In-place editable models are out of scope. Use a `Sendable` DTO plus an `@MainActor` `@Observable` model only if a later request needs the UI to mutate the same object. The service still returns the DTO. The view model creates the observable model on the main actor.

### Errors and loading

The service throws. The view model catches and sets `errorMessage`. The view presents one SwiftUI `.alert` bound to that state. Loading is `isLoading` and a `ProgressView`.

### Previews and tests

Previews and tests build the view model with a mock `WeatherService`. Previews do not call `YumemiWeather`.

## Project settings

Use these when the first session creates the app. Use the Xcode already selected on this Mac. Do not pin an Xcode version or set `DEVELOPER_DIR`.

- SwiftUI app lifecycle.
- Swift 6.
- Default Main Actor isolation on ([SE-0466](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0466-control-default-actor-isolation.md)). Services, protocols, and models that leave the main actor are marked `nonisolated`. View models and the coordinator still carry an explicit `@MainActor`.
- Add `YumemiWeather` with Swift Package Manager from <https://github.com/ymm-oss/ios-training>. The package lives in that repo. The older `yumemi-inc/ios-training` install URL is historical.
- Build and test through the Xcode tools MCP. Do not invent `xcodebuild` flags.
- From session 8 on, tests use Swift Testing (`@Test`, `#expect`).

## Sessions

### 1. Layout

[AutoLayout](https://github.com/ymm-oss/ios-training/blob/main/Documentation/AutoLayout.md)

Match the five screenshots in SwiftUI:

- The weather image is half the screen width, square, and horizontally centered.
- The blue minimum label and the red maximum label sit directly under the image, with no gap. Each label is half the image width.
- The image and the two labels, as one block, are vertically centered.
- Close and Reload sit 80pt below the labels, and their horizontal center matches the labels.

Placeholders only. No API.

### 2. API

[API](https://github.com/ymm-oss/ios-training/blob/main/Documentation/API.md)

Reload fetches a condition and shows the sunny, cloudy, or rainy asset from the session PDFs. The service calls `fetchWeatherCondition()` inside a `@concurrent` method. The view-model method stays `async`.

### 3. Error

[Error](https://github.com/ymm-oss/ios-training/blob/main/Documentation/Error.md)

Switch the service to `fetchWeatherCondition(at:)` for an area such as Tokyo. Map `invalidParameterError` and `unknownError` to distinct alert copy that says what happened and what the user can do. Keep a single alert.

### 4. JSON

[JSON](https://github.com/ymm-oss/ios-training/blob/main/Documentation/JSON.md)

Call `fetchWeather(_:)` and show the condition, the minimum, and the maximum. Parsing stays in the service. Hand-built request JSON is acceptable in this session only.

### 5. Codable

[Codable](https://github.com/ymm-oss/ios-training/blob/main/Documentation/Codable.md)

Replace the hand-built JSON with `Codable` request and response DTOs: `area`, `date`, `weather_condition`, `min_temperature`, `max_temperature`. Use snake_case conversion and the API date format `yyyy-MM-dd'T'HH:mm:ssZZZZZ`. The view model still receives a `Sendable` model.

### 6. Lifecycle

[VC_Lifecycle](https://github.com/ymm-oss/ios-training/blob/main/Documentation/VC_Lifecycle.md)

Use the coordinator. A launch screen appears first. When it appears, the coordinator shows the weather screen. Close returns to the launch screen.

### 7. Foreground refresh

[NotificationCenter](https://github.com/ymm-oss/ios-training/blob/main/Documentation/NotificationCenter.md)

Reload when `scenePhase` becomes `.active` after the app was in the background. Use `scenePhase` for that signal. If an alert is already visible, update that error in place so a second alert does not stack on top.

### 8. Tests

[UnitTest](https://github.com/ymm-oss/ios-training/blob/main/Documentation/UnitTest.md)

Swift Testing on the view model, through a mock `WeatherService`:

- A sunny result sets the displayed condition to sunny. The same for cloudy and rainy.
- The maximum and the minimum temperatures are applied to UI state.

Optional: Codable round-trip tests on the DTOs. The protocol and the injected dependency in the original doc are already `WeatherService`.

### 9. Slow fetch

[ThreadBlock](https://github.com/ymm-oss/ios-training/blob/main/Documentation/ThreadBlock.md)

The service calls `syncFetchWeather` from a `@concurrent` method. That call sleeps the caller. The view model shows `ProgressView` until it returns. The main actor does not call `syncFetchWeather` directly. Keep the session 8 tests passing, and use async tests where the fetch suspends.

### 10. Delegate and 11. Callback

[Delegate](https://github.com/ymm-oss/ios-training/blob/main/Documentation/Delegate.md) and [Callback](https://github.com/ymm-oss/ios-training/blob/main/Documentation/Callback.md)

No app change. Leave delegates and completion handlers out of the app. If the user asks for the session anyway, only confirm that the weather view model is released on Close (`deinit`), then stop.

### 12. Concurrency

[Concurrency](https://github.com/ymm-oss/ios-training/blob/main/Documentation/Concurrency.md)

Point the service at `asyncFetchWeather`. Keep the view model's work in a structured task that cancels when the screen closes, so the view model can deinit. That cancellation is the deinit check from sessions 10 and 11.

### 13. List

[UITableView](https://github.com/ymm-oss/ios-training/blob/main/Documentation/UITableView.md)

Build a `List` from `asyncFetchWeatherList`. Each row shows the icon, the area name, the minimum, and the maximum. Selecting a row opens the existing weather screen with that row's model and does not refetch. Add `.refreshable` only if the user asks for the extra.

### 14. Navigation

[UINavigationController](https://github.com/ymm-oss/ios-training/blob/main/Documentation/UINavigationController.md)

Put the list and the detail in the coordinator's `NavigationStack`. Detail is pushed and pops back. The detail title is the area name. Compare inline and large titles only if the user asks for the extra.

### 15. Bug fix

[BugFix](https://github.com/ymm-oss/ios-training/blob/main/Documentation/BugFix.md)

This session is not part of this app. It is a hunt for four bugs in the upstream UIKit `Example/`, with one issue and one pull request per bug. Do not import `Example/` here. Start it only when the user explicitly asks, and then ask whether they want that original hunt or a review of this SwiftUI app.

## Comments

Write for a developer reading the code, not for the person who requested it.

- Start with what the type or function is, in one short sentence. Add more only for what a reader cannot see in the code, such as a constraint, a quirk, or a contract. Every sentence must tell the reader something new.
- Comment what the code cannot say: a hidden constraint, an API quirk, a workaround, or a contract the caller relies on. Give the reason, and use as many sentences as that takes.
- Do not restate what the code shows. If a name or a setting makes it obvious, a comment adds nothing.
- Do not narrate your process or explain why you chose an approach. That belongs in the commit message or the chat.
- Do not mention things that do not exist in the code, such as a field you chose not to add.
- Use the project's vocabulary, such as "request body" and "response body". Do not invent new terms.
- When unsure, leave the comment out. Before finishing, re-read every comment you wrote as a reviewer.

## Checklist

Before finishing a session:

- Each new type sits in the layer its state requires, with the isolation in the table above.
- `WeatherService` is the only caller of `YumemiWeather`.
- Previews use a mock service.
- Comments follow the Comments section.
- Once a project exists, the session builds. Tests pass when the session touches them.
- Stop after the named session.

## Further reading

WWDC25 sessions named by the article:

- [Explore concurrency in SwiftUI](https://developer.apple.com/videos/play/wwdc2025/266/)
- [Embracing Swift concurrency](https://developer.apple.com/videos/play/wwdc2025/268/)
- [Code-along: Elevate an app with Swift concurrency](https://developer.apple.com/videos/play/wwdc2025/270/)
