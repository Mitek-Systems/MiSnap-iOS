# Custom screens

[Digital Identity](../README.md) › [Customization Guide](../customization_guide.md) › Level 3

Replace any of the three screens with your own SwiftUI view or `UIViewController`. The SDK still runs the flow: validation, the handoff to the provider and the result.

## Table of Contents
* [How it works](#how-it-works)
* [Providers screen](#providers-screen)
* [Confirm screen](#confirm-screen)
* [Status screen](#status-screen)
* [Previews](#previews)
* [Provider logos](#provider-logos)

## How it works

```Swift
// SwiftUI
configuration.setProvidersScreen { context in
    MyProvidersView(context: context)
}

// UIKit
configuration.setProvidersScreen(viewController: { context in
    MyProvidersViewController(context: context)
})
```

Your screen gets a context, an `ObservableObject` with live state and actions: use `@ObservedObject` in SwiftUI, or subscribe to its `@Published` properties in UIKit.

* The SDK adds no navigation bar or Close button to a custom screen. Draw your own and call the context's `cancel()` (Providers and Confirm only).
* `MiSnapDigitalIdentityConfiguration`, the `set...` closures and the contexts are `@MainActor`.

## Providers screen

`setProvidersScreen` gets `MiSnapDigitalIdentityProvidersScreenContext`:

| Member | Description |
| :----- | :----- |
| `providers: [MiSnapDigitalIdentityProvider]` | Providers to show |
| `recentProviderIds: [String]` | IDs of recently used providers, most recent first. Stored across sessions, so match them against `providers` |
| `allowsInput: Bool` | `false` after Start, during the handoff to the provider. Ignore taps while it's `false` |
| `showsCancel: Bool` | `true` when your screen should show a Close button |
| `canClearRecents: Bool` | `false` when `maxRecentProviders` is `0`. Hide your "clear" control |
| `select(_:)` | Opens Confirm for a provider |
| `cancel()` | Ends the session with `.cancelled(.userClosed)`. After Start, the SDK asks the user to confirm first |
| `clearRecents()` | Clears recently used providers |

Each `MiSnapDigitalIdentityProvider` has `id`, `name`, `countries` (ISO 3166-1 alpha-2 codes), `logo` (base64 image, `String?`) and `userDataRequirements`. To show a logo, use [Provider logos](#provider-logos).

## Confirm screen

`setConfirmScreen` gets `MiSnapDigitalIdentityConfirmScreenContext`:

| Member | Description |
| :----- | :----- |
| `provider: MiSnapDigitalIdentityProvider` | Selected provider. Build your form from `provider.userDataRequirements` |
| `validateUserInputValue(_ value: String, for field: MiSnapDigitalIdentityUserDataField) throws` | Validates one field as the user types. Throws `MiSnapDigitalIdentityUserDataFieldValidationError` (`.notAllowed`, `.badPattern`). An empty value passes |
| `error: MiSnapDigitalIdentityUserInputValidationError?` | Validation error from the last `submit` |
| `submit(_ userData: [String: String]?)` | Starts verification with the form data (field `key` → value), or `nil` when the provider asks for no data |
| `cancel()` | Closes Confirm and returns to Providers |

> [!IMPORTANT]
> Don't duplicate validation rules or dismiss the screen yourself. After `submit` the SDK closes Confirm, or keeps it and sets `error` if the data is invalid.

`provider.userDataRequirements` (`MiSnapDigitalIdentityUserDataRequirements?`, `nil` when the provider asks for no data):

| Member | Description |
| :----- | :----- |
| `fields: [MiSnapDigitalIdentityUserDataField]` | Fields to show |
| `required: [String]?` | Keys that must be filled in |
| `oneOf`, `anyOf: [MiSnapDigitalIdentityRequiredFields]?` | Alternative sets of keys: exactly one set, or at least one set, must be filled in |
| `dependentRequired: [String: [String]]?` | If a key is filled in, these keys must be filled in too |

Each `MiSnapDigitalIdentityUserDataField` has `key`, `name`, `description` (`String?`), `dataType` (`.string`, `.date`, `.select`, `.image` or `.unknown`), `pattern` (`String?`) and `allowedValues` (`[MiSnapDigitalIdentityUserDataAllowedValue]?`, each with `value` and `label`). Use `name` and `description` as shown: they're in English and can be translated, see [Overriding Providers List text](../localization.md#overriding-providers-list-text).

What to pass to `submit`:
* Keys are field `key`s. All values are strings.
* For a field with `allowedValues`, pass the chosen option's `value`, not its `label`.
* The SDK trims values and drops empty ones.
* The SDK checks `required`, `oneOf`, `anyOf`, `dependentRequired` and each field's `pattern` and `allowedValues`. For all errors, see `MiSnapDigitalIdentityUserInputValidationError`.

<details>
<summary>Example: a minimal Confirm screen</summary>

```Swift
struct MyConfirmView: View {
    @ObservedObject var context: MiSnapDigitalIdentityConfirmScreenContext
    @State private var values: [String: String] = [:]
    @State private var invalidKeys: Set<String> = []

    var body: some View {
        Form {
            ForEach(context.provider.userDataRequirements?.fields ?? [], id: \.key) { field in
                TextField(field.name, text: Binding(
                    get: { values[field.key] ?? "" },
                    set: { value in
                        values[field.key] = value
                        do {
                            try context.validateUserInputValue(value, for: field)
                            invalidKeys.remove(field.key)
                        } catch {
                            invalidKeys.insert(field.key)
                        }
                    }
                ))
                .foregroundColor(invalidKeys.contains(field.key) ? .red : .primary)
            }
            if context.error != nil {
                Text("Check the highlighted fields").foregroundColor(.red)
            }
            Button("Start") {
                context.submit(context.provider.userDataRequirements == nil ? nil : values)
            }
            Button("Cancel", role: .cancel) { context.cancel() }
        }
    }
}

configuration.setConfirmScreen { context in
    MyConfirmView(context: context)
}
```

For brevity, this example shows a text field for every field. In your form, show a picker for fields with `allowedValues` and a date picker for `.date` fields.

</details>

## Status screen

`setStatusScreen` gets `MiSnapDigitalIdentityStatusScreenContext`:

| Member | Description |
| :----- | :----- |
| `provider: MiSnapDigitalIdentityProvider` | Provider the user is verifying with |
| `message: String` | Localized status message |
| `verificationCode: String?` | Code to show to the user for push providers, if the provider returned one |

The Status screen has no actions. In the modal, the user leaves it by swiping down: the SDK asks to confirm, then ends the session with `.cancelled(.userClosed)`. When embedded, your own Back does this, see [5.2. UIKit, embedded](../integration_guide.md#52-uikit-embedded). To learn when the SDK dismisses the screen, see [Present the UX](../integration_guide.md#5-present-the-ux).

```Swift
configuration.setStatusScreen { context in
    MyStatusView(context: context)
}

struct MyStatusView: View {
    @ObservedObject var context: MiSnapDigitalIdentityStatusScreenContext

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text(context.provider.name).font(.headline)
            Text(context.message)
            if let code = context.verificationCode {
                Text(code).font(.largeTitle.monospaced())
            }
        }
    }
}
```

## Previews

Each context has a `preview(...)` factory for SwiftUI previews and tests: `.preview(providers:)` for Providers, `.preview(provider:)` for Confirm and `.preview(provider:message:verificationCode:)` for Status. Their other parameters have defaults.

```Swift
#Preview {
    let providers = (try? MiSnapDigitalIdentityController(with: fixtureData, redirectUri: "yourapp://digital-identity/callback").providers) ?? []
    return MyProvidersView(context: .preview(providers: providers))
}
```

`fixtureData` is a Providers List JSON file in your app or test bundle. `MiSnapDigitalIdentityController` comes from `MiSnapDigitalIdentity`.

## Provider logos

In a custom screen, `MiSnapDigitalIdentityProviderLogo.image(for:side:fallbackColors:)` returns the same logo as the SDK, or an initials image if the provider has none.

---

Next: [Localization](../localization.md): change text and add languages.
