# MC AI Usage

A native macOS menu bar app and desktop widget that shows how much of your Anthropic subscription limits is left.

It only reads usage numbers. It never sends prompts to a model, so it uses none of your quota.

<img src="docs/panel.png" width="280" alt="Usage bars: Session with 86% left and Weekly with 75% left are green, Fable with 56% left is red because it is behind the time marker">

*Rendered from the app's own views with example values.*

> This is an unofficial personal project, not affiliated with or endorsed by Anthropic. It reads an undocumented endpoint that may change or stop working at any time.

## Features

- Remaining share of the 5-hour session limit, the weekly limit and any per-model limits, with reset countdowns
- Hour or day marks on each bar, and a marker for the time left in the window
- Small, medium and large desktop widgets
- Refresh every 3 minutes, or on demand
- Optional launch at login

## Bar colors

| Color | Meaning |
|---|---|
| Red | Less of the limit is left than time in the window, or less than 10% is left |
| Orange | On pace, but 25% or less is left |
| Green | On pace, with more than 25% left |

For example, with 56% of a weekly limit left and 68% of the week still to go, the bar is red.

## Requirements

- macOS 27 and Xcode 27
- An Apple ID for signing; a free Personal Team is enough
- [XcodeGen](https://github.com/yonaskolb/XcodeGen), to regenerate the project after editing `project.yml`

## Building

1. Clone the repository.

2. Create `MCAIUsage/Config/AnthropicEndpoints.local.plist`. The build fails without it. The service addresses are deliberately not included in this repository, so you have to supply them yourself:

   | Key (string) | Value |
   |---|---|
   | `baseURL` | Base address of the web app |
   | `organizationsPath` | Path that lists your organizations |
   | `usagePath` | Path of the usage data, containing the placeholder `{organization}` |
   | `sessionCookieName` | Name of the session cookie |

3. Replace the Team ID `J8WXGTF8GR` with your own in `project.yml` and `Shared/AppGroup.swift`. Replace `com.mustafacoshkun` with your own prefix in those files and in both `.entitlements` files, so that the App Group identifier matches everywhere.

4. Generate the project, build it and install the app:

   ```sh
   xcodegen generate
   xcodebuild -scheme MCAIUsage -configuration Release -derivedDataPath build build
   ditto build/Build/Products/Release/MCAIUsage.app /Applications/MCAIUsage.app
   open /Applications/MCAIUsage.app
   ```

Turn on **Launch at login** only from the copy in `/Applications`. Otherwise macOS may keep starting an old development build.

## Setup

1. Open **Settings…** from the menu bar panel.
2. Paste the session cookie from your signed-in browser session and click **Save**.
3. If you belong to several organizations, the app prefers a Team or Enterprise one. To choose another, enter its organization ID and click **Apply**.
4. Add the **MC AI Usage** widget to your desktop.

When the panel shows "Session expired", paste a new cookie.

## Privacy

- The session cookie is stored only in your login Keychain. Treat it like a password: it gives access to your account.
- The cookie is sent only to the address in your local configuration file.
- The widget never sees the cookie. It reads cached usage numbers from a shared App Group container.
- There is no analytics or tracking.

## Project structure

| Folder | Contents |
|---|---|
| `MCAIUsage` | Menu bar app: fetching, Keychain, settings |
| `MCAIUsageWidget` | Widget extension that displays the cached data |
| `Shared` | Usage model, cache and views used by both |

Each data source implements the `UsageProvider` protocol, so others can be added without changing the widget.

## License

[MIT](LICENSE)
