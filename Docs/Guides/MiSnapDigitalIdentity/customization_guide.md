# Customization Guide

[Digital Identity](README.md) › Customization Guide

The UX works out of the box: you don't have to customize anything. When you want it to match your app, pick the level you need. You can mix levels.

| Level | What you change | Guide |
| :----- | :----- | :----- |
| 1 | Colors, fonts, background, cards, logo shape. Recent providers, search, timeout | [Theme and parameters](customization/theme.md) |
| 2 | Start and Close buttons, spinner, provider row | [Styles](customization/styles.md) |
| 3 | Whole screens: Providers, Confirm or Status | [Custom screens](customization/custom_screens.md) |
| | UX text and languages | [Localization](localization.md) |

> [!NOTE]
> This guide applies only if you use `MiSnapDigitalIdentityUX`. To build your own UI, see [SDK only](sdk_only.md).

For a working example, see [DigitalIdentityViewModel.swift](../../../Examples/Apps/MiSnapSampleApp/MiSnapSampleApp/Features/DigitalIdentity/DigitalIdentityViewModel.swift) in `MiSnapSampleApp`.

## Configuration

Put all customization in one `MiSnapDigitalIdentityConfiguration` and pass it as the `configuration` argument of `MiSnapDigitalIdentitySession` (see [Create a session](integration_guide.md#4-create-a-session)):

```Swift
let configuration = MiSnapDigitalIdentityConfiguration()
    .withCustomTheme { theme in
        theme.accent = .systemIndigo
    }
```

## Level 1. Theme and parameters

Set brand colors and fonts, pick a card style and logo shape, and tune behavior such as recent providers and search. No views to write.

```Swift
.withCustomTheme { theme in
    theme.accent = UIColor(named: "BrandAccent")
    theme.cardStyle = .glass
}
```

[Theme and parameters →](customization/theme.md)

## Level 2. Styles

Use your own SwiftUI button and progress styles, or your own provider row. The SDK keeps the screens and behavior.

```Swift
configuration.setPrimaryButtonStyle(BrandButtonStyle())
```

[Styles →](customization/styles.md)

## Level 3. Custom screens

Replace a whole screen with your own SwiftUI view or `UIViewController`. The SDK still runs the flow and gives your screen its state and actions.

```Swift
configuration.setStatusScreen { context in
    MyStatusView(context: context)
}
```

[Custom screens →](customization/custom_screens.md)

---

Back to [Digital Identity](README.md).
