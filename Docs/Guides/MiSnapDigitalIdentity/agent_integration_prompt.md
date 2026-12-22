# Integrating with an AI coding agent

[Digital Identity](README.md) › AI coding agents

If you use an AI coding agent (for example Claude Code, Cursor, Codex or GitHub Copilot), give it the integration instructions in one of these ways:

| Way | Best for |
| :----- | :----- |
| [Skill](#skill-recommended) (recommended) | Install once. The agent uses it whenever a task involves Digital Identity |
| [Prompts](#prompts) | Paste once to integrate or customize the SDK |
| [Rules for your repository](#rules-for-your-repository) | Keep in your repository so the agent follows them whenever it changes this code later |

> [!IMPORTANT]
> Review every change the agent makes.

## Skill (recommended)

The [misnap-digital-identity](skills/misnap-digital-identity/SKILL.md) skill has the same steps and rules as the [integration prompt](#integrate-the-sdk). The agent finds the details it needs in your code, or asks you.

Install it with the [skills](https://github.com/vercel-labs/skills) CLI. It supports Claude Code, Cursor, Codex and many other agents, and asks which ones to install for:

```bash
npx skills add https://github.com/Mitek-Systems/MiSnap-iOS/tree/main/Docs/Guides/MiSnapDigitalIdentity/skills/misnap-digital-identity
```

Or copy the `skills/misnap-digital-identity` folder into your agent's skills folder, for example `.claude/skills/` in your project for Claude Code.

## Prompts

### Integrate the SDK

Copy it as is. The agent finds the details it needs in your code, or asks you. To skip the questions, add the answers below the prompt, for example `Use SwiftUI, embedded, countries es and it`.

```text
Integrate MiSnapDigitalIdentity and MiSnapDigitalIdentityUX (Mitek, iOS 15+) into this app.

Read these first and follow them exactly. Don't guess APIs. If you can't open a link, or the docs don't cover something, stop and ask. If you can't ask, choose the simplest option and list it in your summary:
- Integration guide: https://github.com/Mitek-Systems/MiSnap-iOS/blob/main/Docs/Guides/MiSnapDigitalIdentity/integration_guide.md
- Customization guide: https://github.com/Mitek-Systems/MiSnap-iOS/blob/main/Docs/Guides/MiSnapDigitalIdentity/customization_guide.md (and the pages it links to)
- Localization: https://github.com/Mitek-Systems/MiSnap-iOS/blob/main/Docs/Guides/MiSnapDigitalIdentity/localization.md
- Your backend: https://github.com/Mitek-Systems/MiSnap-iOS/blob/main/Docs/Guides/MiSnapDigitalIdentity/backend.md
- Working example (for reference only; the guides win if they differ): https://github.com/Mitek-Systems/MiSnap-iOS/tree/main/Examples/Apps/MiSnapSampleApp/MiSnapSampleApp/Features/DigitalIdentity

Before you start, get these from me or the codebase. Ask for anything you can't find. If you can't ask, use the default:
- UI framework: UIKit or SwiftUI. Default: what the app already uses
- Presentation: modal or embedded. Default: modal
- Redirect URI: a custom scheme URI. Pass one unless you know that no provider redirects (then pass nil). https doesn't work. The scheme doesn't need to be registered in Info.plist. Default: <scheme>://digital-identity/callback, using a URL scheme the app already declares. If it declares none, ask
- Countries to offer. Default: all (pass nil)
- The app's own backend endpoints (not Mitek's) that return the Providers List, accept the Start payload, report when a verification session is done, and return the verification result. No default: if you can't find them, stub them and say so. Stubs must throw, never return success

Tasks:
1. Add the localization files from https://github.com/Mitek-Systems/MiSnap-iOS/tree/main/Assets/MiSnapDigitalIdentity to the app target, as groups, so the .strings files end up in the app bundle (without Xcode, copy the folder into the target's source folder). es.lproj is optional.
2. Add the MiSnapDigitalIdentity and MiSnapDigitalIdentityUX products with Swift Package Manager from https://github.com/Mitek-Systems/MiSnap-iOS.git: up to the next major version from the latest release.
3. When the user starts verification, fetch the Providers List from the backend, then create MiSnapDigitalIdentitySession with it, then present it. The fetch is async and can fail: show an error and don't present. Ignore new taps while the fetch or a session is running.
4. In startVerification, send request.payload (encrypted Data) to the backend unchanged and return its response, the verification session JSON, as Data, unchanged.
5. In awaitVerification, return when the backend reports that verificationSession.sessionId is done, and throw when it reports that the session failed, expired or was cancelled.
6. Present the UX as described in the integration guide: section 5.1 (UIKit modal), 5.2 (UIKit embedded) or 5.3 (SwiftUI).
7. In onResult, switch over every case of result.outcome (MiSnapDigitalIdentityOutcome) and end with @unknown default (the enums aren't frozen); don't use a plain default. If result.sessionId isn't nil, get the verification result from the backend: it can complete even after a cancellation or failure. If it's nil, the SDK never received a verification session, but your backend may still have created one (for example, after a timeout): handle it there. For cancellations and failures, use the app's existing error and cancel handling. If there is none, a simple alert for failures is enough; cancellations can stay silent.

Rules:
- Don't call Mitek APIs from the app and don't put Mitek credentials in the app. Only the backend talks to Mitek.
- Don't add a license key. MiSnapDigitalIdentity doesn't use one.
- Don't build your own providers, form or status UI unless asked. Use the SDK UX and MiSnapDigitalIdentityConfiguration to customize it.
- Don't duplicate input validation. The SDK validates user data.
- Don't treat .verificationFinished as "verified". The backend result is the source of truth: the user is verified only if Get User Info returns judgement Authentic.
- Don't invent a URL scheme the app doesn't declare. If you need one, ask.
- Create a new session every time the user starts verification. Capture a local backend client in the session closures instead of self. If a closure uses self, capture it weakly and throw if self is nil.
- UIKit modal: in onResult, if the modal is still presented, dismiss it first, then handle the result. Don't wrap the modal in your own navigation controller.
- UIKit embedded: remove the controller in onResult. The system back button and swipe end the session; replace them only to confirm before stopping a running verification.
- Keep the session in a property while it runs and set it to nil in onResult.
- The session and its closures are @MainActor. Keep the backend client Sendable or main-actor-isolated.
- Don't use try!.

When done, list the files you changed and how to test the flow. A full verification needs the real backend.
```

### Customize the UX

Use it after the SDK is integrated. Add what you want below the prompt, for example `Use our brand colors and the glass card style`.

```text
Customize the MiSnapDigitalIdentityUX screens in this app to match its design. MiSnapDigitalIdentity is already integrated.

Read these first and follow them exactly. Don't guess APIs. If you can't open a link, or the docs don't cover something, stop and ask. If you can't ask, choose the simplest option and list it in your summary:
- Customization guide: https://github.com/Mitek-Systems/MiSnap-iOS/blob/main/Docs/Guides/MiSnapDigitalIdentity/customization_guide.md (and the pages it links to)
- Localization: https://github.com/Mitek-Systems/MiSnap-iOS/blob/main/Docs/Guides/MiSnapDigitalIdentity/localization.md

Tasks:
1. Find the app's colors, fonts and corner radius, for example in the asset catalog or the design system code. Set them with withCustomTheme. Use dynamic colors for light and dark mode.
2. If the app has its own button style, set it with setPrimaryButtonStyle.
3. Put all customization in one MiSnapDigitalIdentityConfiguration and pass it as the configuration argument where MiSnapDigitalIdentitySession is created.

Rules:
- Use the lowest level that does the job: theme first, then styles. Build custom screens only if I ask.
- Don't change the flow, the validation or the UX text unless I ask.
- Don't use try!.

When done, list what you changed and which screens to check, in light and dark mode.
```

## Rules for your repository

Add these rules to the file your agent reads for project instructions:

| Agent | File |
| :----- | :----- |
| Claude Code | `CLAUDE.md` |
| Cursor | A new file in `.cursor/rules/`, or `AGENTS.md` |
| GitHub Copilot | `.github/copilot-instructions.md` |
| Codex and other agents | `AGENTS.md` |

```markdown
## MiSnapDigitalIdentity

- Follow https://github.com/Mitek-Systems/MiSnap-iOS/blob/main/Docs/Guides/MiSnapDigitalIdentity/integration_guide.md. Don't guess APIs.
- Don't call Mitek APIs from the app or put Mitek credentials in it. Only the backend talks to Mitek.
- Don't treat `.verificationFinished` as "verified". Get the result from the backend using `result.sessionId`: verified only if `judgement` is `Authentic`.
- Don't duplicate input validation or rebuild the SDK screens unless asked. Customize with `MiSnapDigitalIdentityConfiguration`.
- Create a new `MiSnapDigitalIdentitySession` for every attempt. The session and its closures are `@MainActor`.
- Switch over `result.outcome` with `@unknown default`, not a plain `default`.
```
