# Integration Guide

[Digital Identity](README.md) › Integration Guide

Please refer to [MiSnapSampleApp](../../../Examples/Apps/MiSnapSampleApp) as a working example. Schemes: `MiSnapSampleUIKit` (UIKit) and `MiSnapSampleSwiftUI` (SwiftUI). Digital Identity code is in `Features/DigitalIdentity`.

`MiSnapDigitalIdentity` requires iOS 15.0 or newer. It doesn't require a license key, Info.plist keys or capabilities.

Using an AI coding agent? See [Integrating with an AI coding agent](agent_integration_prompt.md) for a skill, prompts and rules.

## Table of Contents
* [Quick start](#quick-start)
* [1. Obtain the SDK(s)](#1-obtain-the-sdks)
* [2. How it works](#2-how-it-works)
* [3. Redirect URI](#3-redirect-uri)
* [4. Create a session](#4-create-a-session)
* [5. Present the UX](#5-present-the-ux)
* [6. Handle the result](#6-handle-the-result)

## Quick start

1. Add `MiSnapDigitalIdentity`, `MiSnapDigitalIdentityUX` and the localization files to your app, see [1. Obtain the SDK(s)](#1-obtain-the-sdks).
2. On your backend, add the Mitek calls, see [Your backend](backend.md).
3. Create a session and present it:

```Swift
let backend = self.backend // Your own `Sendable` client for your backend
let session = try MiSnapDigitalIdentitySession(
    providers: providersData, // The Providers List JSON from your backend
    redirectUri: "yourapp://digital-identity/callback",
    startVerification: { request in
        try await backend.start(payload: request.payload)
    },
    awaitVerification: { verificationSession in
        try await backend.waitUntilCompleted(sessionId: verificationSession.sessionId)
    },
    onResult: { result in
        // Dismiss the modal if it's still shown (see 5.1), then check `result.sessionId` on your backend
    }
)
self.session = session // Keep a reference while it runs
present(session.makeModalViewController(), animated: true)
```

4. Get the verification result from your backend, see [6. Handle the result](#6-handle-the-result).

The rest of this guide explains each step. To change the look, see [Customization Guide](customization_guide.md). To build your own UI, see [SDK only](sdk_only.md).

## 1. Obtain the SDK(s)
Install MiSnapDigitalIdentity with Swift Package Manager (recommended, see Apple's [installation guide](https://developer.apple.com/documentation/swift_packages/adding_package_dependencies_to_your_app)) or manually.

## 1.1. SDK and UX/UI
Recommended. To build your own UI, skip to [1.2](#12-sdk-only).

### Localization files (required)

The SDK doesn't include UX text: it reads it from your app's bundle. Without these files, the UX shows keys such as `di_ux_status_title` instead of text. Add them with either integration method:
* Copy the [MiSnapDigitalIdentity](../../../Assets/MiSnapDigitalIdentity) folder into your project's location
* In Xcode, File > Add Files to "YourAppName"...
* Select copied folder and make sure:
    * `Create groups` option is selected in `Added folders` section
    * All necessary targets are checked in `Add to targets` section

The folder has English and Spanish (`es.lproj`). Spanish is shown only when the app runs in Spanish and `es.lproj` is included; leave it out to disable Spanish. To change the text or add a language, see [Localization](localization.md).

### Swift Package Manager

Add the following repository url:

`https://github.com/Mitek-Systems/MiSnap-iOS.git`

then check `MiSnapDigitalIdentity` and `MiSnapDigitalIdentityUX` checkboxes in a list of Package Products. Use the "Up to Next Major Version" dependency rule.

### Manual integration

From [Common](../../../SDKs/Common) copy:
* MiSnapCore.xcframework

From [MiSnapDigitalIdentity](../../../SDKs/MiSnapDigitalIdentity) copy:
* MiSnapDigitalIdentity.xcframework
* MiSnapDigitalIdentityUX.xcframework

Add all copied artifacts to your Xcode project under "Frameworks, Libraries, and Embedded Content".

Make sure `Embed & Sign` is chosen as Embed option.

Set valid path(s) to copied artifacts in `Framework Search Paths` under `Build Settings` tab.

> [!WARNING]
> Copy `MiSnapDigitalIdentity` and `MiSnapDigitalIdentityUX` from the same release. If the versions don't match, the app terminates when you create a session.

## 1.2. SDK only

To build your own UI without `MiSnapDigitalIdentityUX`, see [SDK only](sdk_only.md).

## 2. How it works

The user picks a digital identity provider (for example, a national eID or a wallet app), enters the data it asks for and verifies with it:

```mermaid
sequenceDiagram
    participant App as Your app
    participant SDK as MiSnapDigitalIdentity
    participant Backend as Your backend
    participant Mitek
    participant Provider
    Backend->>Mitek: List Providers
    Backend-->>App: Providers List JSON
    App->>SDK: Create a session
    Note over SDK: User picks a provider and enters data
    SDK->>Backend: startVerification (encrypted Start payload)
    Backend->>Mitek: Start Flow
    Backend-->>SDK: Verification session JSON
    SDK->>Provider: Hand off the user (browser, wallet app or push)
    SDK->>Backend: awaitVerification
    Backend->>Mitek: Poll Session until done
    Backend-->>SDK: Done
    SDK-->>App: onResult
    App->>Backend: Is the user verified?
    Backend->>Mitek: Get User Info (judgement)
```

The UX has three screens: **Providers** (pick a provider), **Confirm** (enter data and tap Start) and **Status** (shown during verification).

> [!CAUTION]
> Never call Mitek APIs or store Mitek credentials in your app. Only your backend talks to Mitek. For the calls it makes, see [Your backend](backend.md).

## 3. Redirect URI

Pass a `redirectUri` with a custom URL scheme, for example `yourapp://digital-identity/callback`. Some providers verify the user in a browser and then redirect back to your app with this URI.

* Required if at least one provider left after the `countries` filter uses a redirect. Otherwise it's ignored, so if you're not sure, pass one.
* You don't need to register the scheme or handle URLs in your app. The SDK opens the browser with `ASWebAuthenticationSession` and handles the redirect itself.

> [!WARNING]
> `https` redirect URIs (universal links) don't work: the session is created, but the browser never returns to your app.

## 4. Create a session

### 4.1. Add imports

```Swift
import MiSnapDigitalIdentity
import MiSnapDigitalIdentityUX
```

### 4.2. Create the session

Create `MiSnapDigitalIdentitySession` with the Providers List JSON (`Data`) returned by your backend:

```Swift
let backend = self.backend // Your own `Sendable` client for your backend
let session = try MiSnapDigitalIdentitySession(
    providers: providersData, // Providers List JSON returned by your backend
    redirectUri: "yourapp://digital-identity/callback",
    countries: ["es", "it"], // Optional, ISO 3166-1 alpha-2 codes; omit to keep all providers
    configuration: configuration, // Optional, see Customization Guide
    startVerification: { request in
        // Send `request.payload` to your backend; return the verification session JSON
        try await backend.start(payload: request.payload)
    },
    awaitVerification: { verificationSession in
        // Return once your backend reports that `verificationSession.sessionId` is done
        try await backend.waitUntilCompleted(sessionId: verificationSession.sessionId)
    },
    onResult: { result in
        // Handle the result here, see "6. Handle the result"
    }
)
```

### 4.3. Parameters

| Parameter | Required | Description |
| :----- | :----- | :----- |
| `providers` | Yes | The Providers List JSON from Mitek, unchanged |
| `redirectUri` | If any provider uses a redirect | See [3. Redirect URI](#3-redirect-uri) |
| `countries` | No | ISO 3166-1 alpha-2 codes. Keeps only providers that support at least one of them. `nil` or empty keeps all providers |
| `configuration` | No | Customizes the UX, see [Customization Guide](customization_guide.md). Defaults to `MiSnapDigitalIdentityConfiguration()` |
| `startVerification` | Yes | `(MiSnapDigitalIdentityStartRequest) async throws -> Data`. Runs when the user taps Start on the Confirm screen. If it throws, the session ends with `.failed(.hostError)` |
| `awaitVerification` | Yes | `(MiSnapDigitalIdentityVerificationSession) async throws -> Void`. Runs after the handoff, while the Status screen is shown. If it throws, the session ends with `.failed(.hostError)` |
| `onResult` | Yes | `(MiSnapDigitalIdentityResult) -> Void`. Called once per session |

To get every country the providers support (lowercased, alphabetical), call `try MiSnapDigitalIdentitySession.getCountries(for: providersData)`. It throws `MiSnapDigitalIdentityInitializationError` if the Providers List can't be parsed or has no providers for iOS.

### 4.4. Closures and lifetime

> [!IMPORTANT]
> Keep a reference to the session while it runs, for example in a property, so you can call `cancel()`. Set it to `nil` in `onResult`.

* `request.payload` is the encrypted Start payload. Send it to your backend and return its response (the verification session JSON), both unchanged. How the app sends it to your backend is up to you, for example as the raw request body. Your backend base64-encodes it, see [Your backend](backend.md).
* `MiSnapDigitalIdentitySession` and all three closures run on the main actor. In Swift 6, call only `Sendable` or main-actor-isolated backend clients from them.
* When the session ends, the SDK cancels the running closure's `Task`. Errors thrown after that (for example, `CancellationError` from `URLSession`) are ignored.

The session holds strong references to its closures. Capturing a local `backend`, as above, avoids a retain cycle. If a closure uses `self`, capture it weakly. If `self` is gone, throw: the session ends with `.failed(.hostError)`.

```Swift
startVerification: { [weak self] request in
    guard let self else { throw CancellationError() }
    return try await self.backend.start(payload: request.payload)
},
```

### 4.5. Errors

The initializer uses typed throws, `throws(MiSnapDigitalIdentityInitializationError)`, so `error` in your `catch` already has this type:

| Error | When |
| :----- | :----- |
| `.providersParsing(reason:)` | The Providers List can't be parsed. `reason` is for debugging only |
| `.invalidProviders(errorsByProviderId:)` | Providers fail validation. Only providers kept by `countries` are validated |
| `.emptyProviders` | No providers are left for iOS or for `countries` |
| `.missingRedirectUri` | A provider uses a redirect and `redirectUri` is `nil` or empty |
| `.invalidRedirectUri` | A provider uses a redirect and `redirectUri` isn't a valid URL |

## 5. Present the UX

Create a new session every time the user starts verification. Call `makeModalViewController` or `makeEmbeddedViewController` only once per session.

| Your app | How the UX is shown | See |
| :----- | :----- | :----- |
| UIKit | In its own modal, with Close (recommended) | [5.1. UIKit, modal](#51-uikit-modal-recommended) |
| UIKit | Inside your navigation stack or container | [5.2. UIKit, embedded](#52-uikit-embedded) |
| SwiftUI | In a modal | [5.3. SwiftUI](#53-swiftui) |
| SwiftUI | Inside your view hierarchy | [5.3. SwiftUI](#53-swiftui), last paragraph |

### 5.1. UIKit, modal (recommended)

```Swift
present(session.makeModalViewController(), animated: true)
```

It has its own navigation bar, Close button and swipe-down confirmation. Present it directly, not inside your own `UINavigationController` or container.

Pass `style:` to change the presentation style, for example `.fullScreen`. The default is `.pageSheet`.

The SDK dismisses the modal before calling `onResult` only if the session ends before the Status screen (on Providers, Confirm or in the provider's browser). Otherwise it stays on screen, so check and dismiss it:

```Swift
onResult: { [weak self] result in
    guard let self else { return }
    self.session = nil
    if self.presentedViewController != nil {
        self.dismiss(animated: true) { self.handle(result) }
    } else {
        self.handle(result)
    }
}
```

### 5.2. UIKit, embedded

Push or embed the controller in your own container. It has no navigation bar or Close button, and the SDK never removes it: remove it in `onResult`.

```Swift
let controller = session.makeEmbeddedViewController()
self.session = session
navigationController?.pushViewController(controller, animated: true)
```

In `onResult`:
```Swift
onResult: { [weak self] result in
    guard let self else { return }
    self.session = nil
    self.navigationController?.popToViewController(self, animated: true)
    self.handle(result)
}
```

* The system back button and swipe work: if the controller is removed or deallocated while the session is running, the session ends with `.cancelled(.hostCancelled)`.
* Unlike Close in the modal, they don't ask the user to confirm while verification is running. To ask, replace them with your own Back that calls `session.cancel()`, and turn the swipe back on in `onResult`:

```Swift
controller.navigationItem.hidesBackButton = true
controller.navigationItem.leftBarButtonItem = UIBarButtonItem(
    title: "Back", primaryAction: UIAction { [weak self] _ in self?.session?.cancel() } // Confirm first if you like
)
navigationController?.interactivePopGestureRecognizer?.isEnabled = false
```

* `session.cancel()` ends the session with `.cancelled(.hostCancelled)` and calls `onResult` right away. After the session ends, `cancel()` does nothing.

### 5.3. SwiftUI

Use the `miSnapDigitalIdentity` modifier:

```Swift
@State private var isPresented = false
@State private var session: MiSnapDigitalIdentitySession?

var body: some View {
    Button("Verify with Digital ID") {
        do {
            session = try MiSnapDigitalIdentitySession(/* see 4.2 */)
            isPresented = true
        } catch {
            // Log the error: it means the Providers List or `redirectUri` was rejected
        }
    }
    .miSnapDigitalIdentity(isPresented: $isPresented, session: session)
}
```

* Set `session` before setting `isPresented` to `true`. With a `nil` session, `isPresented` is reset to `false`.
* If a view model owns the session, mark it `@MainActor`.
* Pass `style:` to change the presentation style.
* The modifier dismisses the modal and sets `isPresented` to `false` before calling `onResult`.
* Setting `isPresented` to `false`, or removing the view, while the modal is shown ends the session with `.cancelled(.hostCancelled)`.

For an embedded SwiftUI integration, wrap `session.makeEmbeddedViewController()` in a `UIViewControllerRepresentable`, as shown in [MiSnapDigitalIdentityViewControllerRepresentable.swift](../../../Examples/Apps/MiSnapSampleApp/MiSnapSampleApp/Features/DigitalIdentity/SwiftUI/MiSnapDigitalIdentityViewControllerRepresentable.swift).

## 6. Handle the result

### 6.1. Result

`onResult` receives `MiSnapDigitalIdentityResult`:

| Property | Description |
| :----- | :----- |
| `outcome` | How the session ended, see below |
| `providerId` | ID of the provider the user started verification with (`String?`). `nil` if Start was never sent |
| `sessionId` | Verification session ID (`String?`) |
| `mibi` | Session analytics without personal data (`MiSnapMibi`). To send it to your backend, use `mibi.string` (`String?`) |
| `expiresAt` | Verification session expiry (`String?`), as returned by your backend |

`sessionId` and `expiresAt` are `nil` until the SDK accepts the verification session JSON from `startVerification`. After that, they're set for every outcome, including cancellations and failures. The verification may still complete on your backend, so check it there too.

### 6.2. Outcomes

`outcome` is one of the cases below.

#### Finished

| Outcome | Meaning |
| :----- | :----- |
| `.verificationFinished` | The handoff to the provider completed and `awaitVerification` returned without throwing |

#### Cancelled

| Outcome | Meaning |
| :----- | :----- |
| `.cancelled(.userClosed)` | The user tapped Close, or tapped Stop in the confirmation after verification started |
| `.cancelled(.userDismissed)` | The user swiped the modal down before verification started |
| `.cancelled(.hostCancelled)` | Your app cancelled the session (`session.cancel()`, removed the controller or view, or set `isPresented` to `false`) |
| `.cancelled(.browserClosed)` | The user closed the provider's browser |

#### Failed

| Outcome | Meaning | Failure value |
| :----- | :----- | :----- |
| `.failed(.startPayload)` | The SDK couldn't build the Start payload | `MiSnapDigitalIdentityStartPayloadError` |
| `.failed(.verificationSession)` | The verification session JSON from `startVerification` is invalid or doesn't match the selected provider | `MiSnapDigitalIdentityVerificationSessionError` |
| `.failed(.handoff)` | The SDK couldn't hand off the user to the provider: the browser couldn't open, or the provider's app isn't installed | `MiSnapDigitalIdentityOutcome.HandoffFailure`: `.browserUnavailable(description:)` or `.nativeAppUnavailable(description:)` |
| `.failed(.hostError)` | `startVerification` or `awaitVerification` threw | The `Error` your closure threw |
| `.failed(.startVerificationTimeout)` | `startVerification` didn't return within [`startVerificationTimeout`](customization/theme.md#ux-parameters) (60 seconds by default) | None |

The outcome type is `MiSnapDigitalIdentityOutcome`. Its nested `CancelReason` and `Failure` types hold the cases above.

The enums can get new cases in future releases. Switch over every case and add `@unknown default`:

```Swift
switch result.outcome {
case .verificationFinished:
    checkVerificationOnBackend(sessionId: result.sessionId)
case .cancelled(let reason): // `CancelReason`
    handleCancel(reason)
case .failed(let failure): // `Failure`
    handleFailure(failure)
@unknown default:
    handleUnknownOutcome()
}
```

To read a failure value, match the nested case:

```Swift
case .failed(.hostError(let error)):
    log(error)
case .failed(.handoff(.nativeAppUnavailable(let description))):
    log(description)
```

### 6.3. Check the result on your backend

> [!WARNING]
> `.verificationFinished` doesn't mean the user is verified. Get the verification result from your backend using `sessionId`. Your backend polls the session (Digital Identity - Poll Session) until it's `Completed`, then gets the result (Digital Identity - Get User Info): the user is verified only if `judgement` is `Authentic`.

---

Next: [Customization Guide](customization_guide.md): change the look of the UX. Questions? See [FAQ](faq.md).
