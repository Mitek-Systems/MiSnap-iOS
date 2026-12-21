# SDK only (build your own UI)

[Digital Identity](README.md) › SDK only

Use `MiSnapDigitalIdentity` without `MiSnapDigitalIdentityUX` and build every screen yourself.

> [!TIP]
> Most apps don't need this. `MiSnapDigitalIdentityUX` gives you the screens and the flow, and you can still restyle or replace them, see [Customization Guide](customization_guide.md).

## Table of Contents
* [1. Obtain the SDK](#1-obtain-the-sdk)
* [2. Your backend](#2-your-backend)
* [3. Build the flow](#3-build-the-flow)

## 1. Obtain the SDK

Follow [1. Obtain the SDK(s)](integration_guide.md#1-obtain-the-sdks) in the Integration Guide, without `MiSnapDigitalIdentityUX` and the localization files:
* Swift Package Manager: check only `MiSnapDigitalIdentity`.
* Manual integration: copy only `MiSnapCore.xcframework` and `MiSnapDigitalIdentity.xcframework`.

## 2. Your backend

Your backend is the same as with the UX, see [Your backend](backend.md). For the `redirectUri` rules, see [3. Redirect URI](integration_guide.md#3-redirect-uri).

## 3. Build the flow

Use `MiSnapDigitalIdentityController`:

1. Create the controller with the Providers List JSON: `MiSnapDigitalIdentityController(with: providersData, redirectUri: redirectUri, countries: countries)`. For the countries you can pass, use `MiSnapDigitalIdentityController.getCountries(for:)`.
2. Show `controller.providers` and collect the data described by each provider's `userDataRequirements`. Use `controller.validateUserInputValue(_:for:)` to check a field as the user types, and `controller.validateUserInput(_:for:)` to check the whole form.
3. Get the encrypted Start payload with `controller.getVerificationSessionStartPayload(for:userInput:)` and send it to your backend. It validates the user data and throws `MiSnapDigitalIdentityStartPayloadError` if the payload can't be generated, for example when the data is invalid.
4. Pass the verification session JSON from your backend to `controller.getVerificationSession(from:)`. It throws `MiSnapDigitalIdentityVerificationSessionError` if the session isn't valid, including `.unexpectedProvider` when the Start payload was built by a different controller, so use one controller for all steps.
5. Hand off the user to the provider based on `verificationSession.flowType`:
    * `.redirect`: open `flowDetails?.redirectUrl` in `ASWebAuthenticationSession` with the scheme of your `redirectUri` as `callbackURLScheme` and `prefersEphemeralWebBrowserSession = true`
    * `.qr`: open `flowDetails?.deepLinkUrl` (the provider's wallet app)
    * `.push`: the provider sends a push notification to the user. If `flowDetails?.verificationCode` is set, show it to the user
    * Handle `.unknown`, the case for a flow type the SDK doesn't recognize, and add `@unknown default` for cases added in future releases. Neither happens here: `getVerificationSession` throws for unsupported flow types
6. Wait for the verification to finish on your backend: it polls the session, see [Your backend](backend.md).
7. Get session analytics with `controller.getMibi()`.

> [!WARNING]
> Finishing the handoff doesn't mean the user is verified. Get the verification result from your backend: the user is verified only if `judgement` is `Authentic`.

---

Questions? See [FAQ](faq.md).
