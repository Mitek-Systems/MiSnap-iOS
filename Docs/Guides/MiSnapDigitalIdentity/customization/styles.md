# Styles

[Digital Identity](../README.md) › [Customization Guide](../customization_guide.md) › Level 2

Replace individual controls with your own. The SDK keeps the screens, layout and behavior.

Style methods take SwiftUI styles and views, and work in UIKit apps too. `set...` methods don't return the configuration, so they can't be chained.

## Table of Contents
* [Buttons and spinner](#buttons-and-spinner)
* [Provider row](#provider-row)

## Buttons and spinner

```Swift
configuration.setPrimaryButtonStyle(BrandButtonStyle())   // "Start" button
configuration.setCloseButtonStyle(BrandCloseButtonStyle()) // Close buttons, the label is an `xmark` glyph
configuration.setStatusProgressStyle(BrandProgressStyle()) // Spinners on the Status screen and on Providers while Start runs
```

`setPrimaryButtonStyle` and `setCloseButtonStyle` take a SwiftUI `ButtonStyle`, `setStatusProgressStyle` takes a `ProgressViewStyle`.

* The SDK disables the Start button until the form is valid. Read `@Environment(\.isEnabled)` in your style to show the disabled state.
* In landscape, the primary button is only as wide as its label. Add your own side padding.
* On iOS 26 a custom Close style removes the system's glass circle.

## Provider row

`setProviderRow` replaces the content of each row on the Providers screen. The SDK still handles taps and sets the VoiceOver label. Tiles of recently used providers keep the SDK look.

```Swift
configuration.setProviderRow(container: .card) { row in
    HStack {
        row.logo
        VStack(alignment: .leading) {
            Text(row.provider.name)
            Text(row.coverage).font(.footnote)
        }
    }
}
```

`row.coverage` is localized, for example "Netherlands" or "3 countries". Use `container: .plain` if your row draws its own background.

---

Next: [Level 3. Custom screens](custom_screens.md): replace whole screens with your own.
