# Theme and parameters

[Digital Identity](../README.md) › [Customization Guide](../customization_guide.md) › Level 1

Match the UX to your brand with colors and fonts, and tune its behavior. You don't need to write any views.

## Table of Contents
* [Theme](#theme)
* [UX parameters](#ux-parameters)

## Theme

```Swift
let configuration = MiSnapDigitalIdentityConfiguration()
    .withCustomTheme { theme in
        theme.accent = UIColor(named: "BrandAccent")
        theme.background = .gradient(MiSnapDigitalIdentityBackgroundGradient(
            colors: [.systemTeal, .systemIndigo]
        ))
        theme.cardStyle = .glass
        theme.providerLogoShape = .roundedCorners
    }
```

Colors are `UIColor?` and fonts are `UIFont?`: `nil` keeps the system look.

| Property | Description | Default |
| :----- | :----- | :----- |
| `accent` | Buttons, links and selection | System tint |
| `surface` | Cards and sheets | System |
| `background` | `.system`, `.color(UIColor)` or `.gradient(MiSnapDigitalIdentityBackgroundGradient)` | `.system` |
| `primaryText`, `secondaryText` | Text colors | System |
| `error` | Error text and field outlines | System red |
| `titleFont`, `bodyFont` | Fonts. They scale with Dynamic Type | System |
| `fieldBackground` | Text fields and the inline search field | `tertiarySystemFill` |
| `cornerRadius` | Cards, text fields, the inline search field and `.roundedCorners` logos | SDK defaults |
| `cardStyle` | `.system` (cards with separators), `.plain` (no cards) or `.glass` (Liquid Glass on iOS 26, a material before that) | `.system` |
| `spacing` | `.compact`, `.standard` or `.spacious` | `.standard` |
| `searchBarBackground` | `.frosted`, `.clear`, `.matchesBackground` or `.color(UIColor)` | `.frosted` |
| `providerLogoShape` | `.circle` or `.roundedCorners` | `.circle` |
| `providerLogoFallbackColors` | Backgrounds of initials logos, used when a provider has no logo | SDK colors |

> [!TIP]
> Use dynamic colors (for example, from an asset catalog) for light and dark mode.

* A gradient needs at least 2 colors.
* In the modal, iOS draws the `.automatic` search field, so it ignores `fieldBackground`, `cornerRadius` and `searchBarBackground`. To style it, use `providersSearchStyle = .inline`.
* `spacing` doesn't affect [styles](styles.md).

## UX parameters

```Swift
let configuration = MiSnapDigitalIdentityConfiguration()
    .withCustomUxParameters { parameters in
        parameters.maxRecentProviders = 0
        parameters.providersSearchStyle = .inline
    }
```

| Parameter | Description | Default |
| :----- | :----- | :----- |
| `maxRecentProviders` | Maximum number of recently used providers to show. `0` turns them off. The SDK stores provider IDs (no personal data) in `UserDefaults` | `4` |
| `providersSearchStyle` | `.automatic` (navigation bar; inline when embedded), `.inline` (above the list) or `.hidden` | `.automatic` |
| `startVerificationTimeout` | Seconds to wait for `startVerification`. `0` turns it off. On expiry the session ends with `.failed(.startVerificationTimeout)` | `60` |

`withCustomTheme`, `withCustomUxParameters` and `withCustomLocalization` return the configuration, so you can chain them.

---

Next: [Level 2. Styles](styles.md): your own buttons, spinner and provider row.
