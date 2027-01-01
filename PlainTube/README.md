# PlainTube

A small YouTube tweak for iOS 15 and later. Everything is on by default and can be changed in YouTube's settings, under **PlainTube**.

- **Background playback**, including with the screen off
- **Picture in Picture** when you leave the app
- **Ad blocking** in videos, Shorts, search and the feed
- **No pop-ups** for Premium offers and surveys
- **No create (+) button** in the tab bar
- **Segment skipping** for sponsors, self-promotion and subscribe reminders. Intros and end cards are optional

## Build

1. Push this folder and `.github/workflows/plaintube.yml` to your fork.
2. On GitHub, open **Actions > Build PlainTube > Run workflow**.
3. Paste a direct link to a decrypted YouTube IPA, or leave it empty to build only the `.deb`.
4. Download `PlainTube.ipa` from the draft in **Releases** and sign it with your usual sideloading tool.

With [Theos](https://theos.dev), the iOS 16.5 SDK and [YouTubeHeader](https://github.com/PoomSmart/YouTubeHeader) installed, `make package` builds the `.deb` locally.

## When YouTube changes something

The tweak depends on YouTube's internal class names. If a feature stops working after an update, compare the matching file with its source project.

| File | Based on |
| --- | --- |
| `Ads.x` | [YouTube-X](https://github.com/PoomSmart/YouTube-X), [NoYTPremium](https://github.com/PoomSmart/NoYTPremium) |
| `Background.x` | [YouTube-X](https://github.com/PoomSmart/YouTube-X) |
| `PiP.x` | [YouPiP](https://github.com/PoomSmart/YouPiP) |
| `Sideload.x` | [IAmYouTube](https://github.com/PoomSmart/IAmYouTube) |

## Privacy

To find segments, the app sends the first 4 characters of the video ID's hash to `sponsor.ajay.app`. Many videos share those characters, so the server doesn't learn which one you are watching.

## Credits

See [LICENSE](LICENSE) for the projects this is built on. Segment data comes from [SponsorBlock](https://sponsor.ajay.app), licensed CC BY-NC-SA 4.0.
