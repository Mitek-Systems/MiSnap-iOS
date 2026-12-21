# Localization

[Digital Identity](README.md) › Localization

Change the UX text, add languages and translate the text that comes from the Providers List.

This page applies only if you use `MiSnapDigitalIdentityUX`. You add the localization files when you install it, see [Localization files](integration_guide.md#localization-files-required).

## Table of Contents
* [Customizing UX text](#customizing-ux-text)
* [Adding a language](#adding-a-language)
* [Who translates what](#who-translates-what)
* [Overriding Providers List text](#overriding-providers-list-text)
    * [Generating a list of keys](#generating-a-list-of-keys)
* [Notes](#notes)

## Customizing UX text

Edit the values in `MiSnapDigitalIdentityLocalizable.strings`.

The SDK looks for this table in `Bundle.main`. If you moved or renamed it, set `bundle`, `stringsName`, or both:

```Swift
let configuration = MiSnapDigitalIdentityConfiguration()
    .withCustomLocalization { localization in
        localization.bundle = // Your bundle where localization files are located
        localization.stringsName = // Your localization file name
    }
```

## Adding a language

1. Copy `en.lproj/MiSnapDigitalIdentityLocalizable.strings` into a new `<language>.lproj` folder (for example `it.lproj`) and add it to your targets.
2. Translate **every** value in the copied file.

> [!WARNING]
> iOS doesn't fall back to English for missing keys: it shows the key itself. Keep every language's table complete.

## Who translates what

Each kind of text is translated in its own place. Providers List text arrives in English only.

| Text | Translated by |
| :----- | :----- |
| Screen titles, buttons, messages, errors | `MiSnapDigitalIdentityLocalizable.strings` |
| Country names (provider subtitles, search, country fields) | iOS, in the app's language, sorted by name. They don't use override keys, so `fieldKeysTemplate(for:)` doesn't list them |
| Form field names, descriptions and dropdown options | Your override keys, see [Overriding Providers List text](#overriding-providers-list-text) |
| Provider names | Not translated, shown as received |

## Overriding Providers List text

To translate or rename Providers List text, add these keys to `MiSnapDigitalIdentityLocalizable.strings` (or your `stringsName` table). The MiSnap Android SDK uses the same keys.

| Text | Key |
| :----- | :----- |
| Field name | `misnap_dynamic_keys_{providerId}_fields_{fieldKey}_name` |
| Field description | `misnap_dynamic_keys_{providerId}_fields_{fieldKey}_description` |
| Dropdown option | `misnap_dynamic_keys_{providerId}_fields_{fieldKey}_options_{value}_label` |

* `providerId` is the provider's `id`, `fieldKey` is the field's `key` and `value` is the option's `value` (not its label).
* In `providerId`, `fieldKey` and `value`, every character other than `A-Z`, `a-z`, `0-9` and `_` becomes `_`. For example, `my-provider` becomes `my_provider`.
* If a key is missing or blank, the Providers List text is shown.
* Add the keys to every language's table. A key in `en.lproj` only isn't used in other languages.

Examples:

```text
/* providerId = my-provider, fieldKey = nationalId */
"misnap_dynamic_keys_my_provider_fields_nationalId_name" = "National ID";
"misnap_dynamic_keys_my_provider_fields_nationalId_description" = "Your 9-digit national ID number.";

/* providerId = my-provider, fieldKey = idType, option value = PASSPORT */
"misnap_dynamic_keys_my_provider_fields_idType_options_PASSPORT_label" = "Passport";
```

### Generating a list of keys

`fieldKeysTemplate(for:)` prints every override key of your Providers List with its current text:

```Swift
let controller = try MiSnapDigitalIdentityController(with: providersData, redirectUri: "yourapp://digital-identity/callback")
print(MiSnapDigitalIdentityLocalizationConfiguration.fieldKeysTemplate(for: controller.providers))
```

The output looks like this:

```text
/* My Provider (providerId = my-provider) */
"misnap_dynamic_keys_my_provider_fields_idType_name" = "ID type";
"misnap_dynamic_keys_my_provider_fields_idType_description" = "The document you will verify with.";
"misnap_dynamic_keys_my_provider_fields_idType_options_PASSPORT_label" = "PASSPORT";
...
```

Run it again when the Providers List changes to find new keys.

## Notes

* `MiSnapDigitalIdentityUX` follows the app's language, including a per-app language set in iOS Settings. It has no separate language setting.
* Keys ending in `_a11y` contain text read only by VoiceOver. Customize and translate them like any other key.
* Messages meant for developers (for example, configuration errors) are not localized.

---

Back to [Customization Guide](customization_guide.md).
