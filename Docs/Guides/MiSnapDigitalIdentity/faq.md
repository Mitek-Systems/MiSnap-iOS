# Frequently Asked Questions (FAQs)

[Digital Identity](README.md) › FAQ

## Why are some providers from the Providers List not shown?

The SDK removes providers that:
* Aren't offered on iOS.
* Use a verification flow this SDK version doesn't support.
* Support none of the `countries` you pass.

## Why does creating a session throw `missingRedirectUri` or `invalidRedirectUri`?

At least one provider left after the `countries` filter verifies the user in a browser and redirects back to your app. Pass a valid custom-scheme `redirectUri`, for example `yourapp://digital-identity/callback`. See [Redirect URI](integration_guide.md#3-redirect-uri).

## Why does creating a session throw `MiSnapDigitalIdentityInitializationError.emptyProviders` when I pass `countries`?

No provider supports any of the given countries. Use `MiSnapDigitalIdentitySession.getCountries(for:)` to get the countries you can pass.

## The outcome is `.verificationFinished`. Is the user verified?

Not necessarily. Get the verification result from your backend using `sessionId`: the user is verified only if `judgement` is `Authentic`. See [Handle the result](integration_guide.md#6-handle-the-result).

## Some text is shown in English while the app runs in another language. Why?

Form field names, descriptions and dropdown options come from the Providers List, which is in English. Translate them with [override keys](localization.md#overriding-providers-list-text).

## Can MiSnapDigitalIdentity be used with MiSnapWorkflow?

Not at the moment. Use `MiSnapDigitalIdentitySession` on its own, see [Present the UX](integration_guide.md#5-present-the-ux).

---

Back to [Digital Identity](README.md).
