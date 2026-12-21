---
name: misnap-digital-identity
description: Integrate or change Mitek MiSnap Digital Identity (MiSnapDigitalIdentity, MiSnapDigitalIdentityUX) in an iOS app. Use when the user asks to add identity verification, an ID check, eID, digital ID, KYC or a "Verify identity" button to an iOS app, mentions Mitek or MiSnap digital identity, or works with MiSnapDigitalIdentitySession, MiSnapDigitalIdentityResult or the Digital Identity UX customization.
---

# MiSnapDigitalIdentity integration

Follow the Mitek guides exactly. Don't guess APIs. If a guide can't be opened or doesn't cover something, ask the user. If you can't ask, choose the simplest option and list it in your summary.

- Integration guide: https://github.com/Mitek-Systems/MiSnap-iOS/blob/main/Docs/Guides/MiSnapDigitalIdentity/integration_guide.md
- Customization guide: https://github.com/Mitek-Systems/MiSnap-iOS/blob/main/Docs/Guides/MiSnapDigitalIdentity/customization_guide.md (and the pages it links to)
- Localization: https://github.com/Mitek-Systems/MiSnap-iOS/blob/main/Docs/Guides/MiSnapDigitalIdentity/localization.md
- Your backend: https://github.com/Mitek-Systems/MiSnap-iOS/blob/main/Docs/Guides/MiSnapDigitalIdentity/backend.md
- Working example (reference only; the guides win if they differ): https://github.com/Mitek-Systems/MiSnap-iOS/tree/main/Examples/Apps/MiSnapSampleApp/MiSnapSampleApp/Features/DigitalIdentity

## Before you start

Get these from the user or the codebase. Ask for anything you can't find. If you can't ask, use the default:
- UI framework: UIKit or SwiftUI. Default: what the app already uses
- Presentation: modal or embedded. Default: modal
- Redirect URI: a custom scheme URI. Pass one unless you know that no provider redirects (then pass `nil`). `https` doesn't work. You don't need to register the scheme in Info.plist. Default: `<scheme>://digital-identity/callback`, using a URL scheme the app already declares. If it declares none, ask
- Countries to offer. Default: all (pass `nil`)
- The app's own backend endpoints (not Mitek's) that return the Providers List, accept the Start payload, report when a verification session is done, and return the verification result. No default: if you can't find them, stub them and say so. Stubs must throw, never return success

## Steps

1. Add the localization files from https://github.com/Mitek-Systems/MiSnap-iOS/tree/main/Assets/MiSnapDigitalIdentity to the app target, as groups, so the `.strings` files end up in the app bundle (without Xcode, copy the folder into the target's source folder). `es.lproj` is optional.
2. Add the `MiSnapDigitalIdentity` and `MiSnapDigitalIdentityUX` products with Swift Package Manager from https://github.com/Mitek-Systems/MiSnap-iOS.git: up to the next major version from the latest release.
3. When the user starts verification, fetch the Providers List from the backend, then create `MiSnapDigitalIdentitySession` with it, then present it. The fetch is async and can fail: show an error and don't present. Ignore new taps while the fetch or a session is running.
4. In `startVerification`, send `request.payload` (encrypted `Data`) to the backend unchanged and return its response, the verification session JSON, as `Data`, unchanged.
5. In `awaitVerification`, return when the backend reports that `verificationSession.sessionId` is done, and throw when it reports that the session failed, expired or was cancelled.
6. Present the UX as described in the integration guide: section 5.1 (UIKit modal), 5.2 (UIKit embedded) or 5.3 (SwiftUI).
7. In `onResult`, switch over every case of `result.outcome` and end with `@unknown default`; don't use a plain `default`. If `result.sessionId` isn't `nil`, get the verification result from the backend: it can complete even after a cancellation or failure. If it's `nil`, the SDK never received a verification session, but your backend may still have created one (for example, after a timeout): handle it there. For cancellations and failures, use the app's existing error and cancel handling. If there is none, a simple alert for failures is enough; cancellations can stay silent.

## Rules

- Don't call Mitek APIs from the app and don't put Mitek credentials in the app. Only the backend talks to Mitek.
- Don't add a license key. MiSnapDigitalIdentity doesn't use one.
- Don't build your own providers, form or status UI unless asked. Use the SDK UX and `MiSnapDigitalIdentityConfiguration` to customize it.
- Don't duplicate input validation. The SDK validates user data.
- Don't treat `.verificationFinished` as "verified". The backend result is the source of truth: the user is verified only if Get User Info returns `judgement` `Authentic`.
- Don't invent a URL scheme the app doesn't declare. If you need one, ask.
- Create a new session every time the user starts verification. Keep it in a property while it runs and set it to `nil` in `onResult`.
- Capture a local backend client in the session closures instead of `self`. If a closure uses `self`, capture it weakly and throw if `self` is `nil`.
- The session and its closures are `@MainActor`. Keep the backend client `Sendable` or main-actor-isolated.
- UIKit modal: in `onResult`, if the modal is still presented, dismiss it first, then handle the result. Don't wrap the modal in your own navigation controller.
- UIKit embedded: remove the controller in `onResult`. The system back button and swipe end the session; replace them only to confirm before stopping a running verification.
- Don't use `try!`.

When done, list the files you changed and how to test the flow. A full verification needs the real backend.
