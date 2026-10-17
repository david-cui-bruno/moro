# Moro for iPhone

Native SwiftUI implementation of the family recipe prototype. Separate from Sidequest.

## Run

Requires Xcode 26.x (currently built with 26.5), iOS 18+, and XcodeGen.

```sh
cp Config/Example.xcconfig Config/Local.xcconfig # fill public project settings
xcodegen generate
open Moro.xcodeproj
```

Select the Moro scheme and an iPhone simulator, then Run. For a physical iPhone, select your signing team. Bundle identifier: `com.moro.recipes`. `project.yml` is the source for the generated Xcode project. Swift Package Manager resolves Lottie and Supabase automatically. Local.xcconfig is ignored; the app never contains a service-role key or Google credentials.

## Working in this first build

- Cookbook with Moro seal, Young Serif titles, paper illustration, search and native tabs.
- Recipe card with Recipe / Ingredients / Tools sections, save state and editing.
- Sample envelope gift opens the recipe. No fabricated voice recording; real messages can be recorded.
- Seven-step tomato egg cooking flow; timer start/pause and navigation; optional family note.
- Lottie-ready stage: add `tomato-egg-step-1.json` through `tomato-egg-step-7.json` and referenced images to app resources. Missing animations display clearly identified SF Symbol placeholders. Reduced Motion shows the initial pose. No cooking motion has been authored yet.
- Finish photo selection, native share sheet, thank-you saved locally with its photo, and sent when signed in.
- Recipe-specific conversation records, with cloud sending after sign-in.
- VisionKit multi-page camera scanner on supported devices; PhotosPicker imports up to ten pages.
- Apple Vision accurate OCR requests English, simplified Chinese, and traditional Chinese where supported by the installed OS. Original scan and transcription are retained.
- Editable recipe review with AI organization, manually editable ingredients/tools/steps, and recoverable drafts.
- SwiftData storage persists recipes, original scans, drafts, messages and photos on this device.

The fixed recipe/cooking layout uses an adaptive scrolling fallback when content or accessibility text cannot fit. Camera scanning needs a real supported device; simulator testing uses photo import.

## Connected cloud features

- Separate Moro Supabase project (`fwvkibymioaqxjzrbugp`) in the framewise Free organization. No Sidequest project changes.
- Email magic-link/code sessions. Apple’s App ID and native entitlement are registered, and the Apple provider is enabled for `com.moro.recipes`. Real Apple sign-in still requires testing with an Apple account on a signed device. Google’s dedicated web OAuth client is connected to Supabase with only the Moro auth callback. Google consent remains External / Testing, with `david@framewisehealth.com` as a test user. Basic identity-only sign-in is exempt from Google’s test-user allowlist requirement, so other Google accounts can also sign in. Native Google sign-in completed end to end with the owner’s existing Google session: consent returned to Moro, and the account screen showed the authenticated email and shared-recipe refresh. The default Supabase mail service has delivery/rate restrictions; configure a production sender before launch.
- Explicit private cloud cookbook upload from recipe review. Gift creation also uploads the owner’s recipe, scans and notes. Local editing is preserved; refresh downloads new/shared recipes rather than overwriting owned local edits. This is manual backup, not conflict-resolving sync between editing devices.
- Email-bound or first-recipient gift links, seven-day acceptance window, private text/audio greeting, recipient read-only recipes, owner revocation. `moro://gift?token=…` requires the app installed; universal links/web fallback are future work.
- Recipe conversations with authenticated sending, photos on thank-you messages, ten-second refresh while open, and explicit retry for locally saved unsent messages. These are recipe participant conversations, not one-to-one private DMs.
- AAC voice recording/playback: 15-second gift/recipe introductions and up to 60 seconds per cooking step. Changing steps clears their recordings to prevent mismatches. Real-device microphone/audio-route testing remains necessary.
- Cloud Run + Vertex Gemini organization of original text/images, with optional separate English / simplified Chinese / traditional Chinese translation and uncertainty warnings. Original scans survive OCR failures. User review is required.
- Server checks Supabase sessions before calling Vertex; 20 imports per user/day and 100 total/day, max one service instance. These are usage controls, not a dollar billing cap. Credit coverage has not been verified.
- Private storage, row access rules, expiring single-recipient invitations and verified-email binding live in `supabase/migrations/`. Private uploads use zero cache lifetime; downloads use a fresh cache nonce. Revocation blocks fresh reads and removes shared local recipes on refresh; it cannot erase copies someone already downloaded.

Cloud project: `moro-recipes-20261017`; region `us-central1`. Import endpoint: `https://moro-importer-978814153641.us-central1.run.app`. It exposes health publicly and requires a valid app session for `/organize`. Runtime uses a dedicated Vertex service account without downloaded keys. [Cloud Run public endpoint guidance](https://docs.cloud.google.com/run/docs/authenticating/public) explains the invoker-check setting used with domain-restricted organizations.

## Still needed before release

- Test native Apple sign-in end to end and repeat Google sign-in on a physical device. Complete branding and publishing before a public release.
- Designer’s seven actual cooking animation exports. Player integration exists; the instruction graphics are still marked placeholders.
- Real-device scanner, microphone and audio interruption testing; handwritten multilingual fixtures beyond the printed OCR fixture.
- Production mail sender, app privacy/account deletion flows, push notifications, background timer alerts, complete interface localization and universal invitation links.
- Durable background upload/retry, cross-device editing conflict handling and automatic orphan-media cleanup. This is a development build, not an App Store-ready release.

## Checks

Four Swift Testing checks cover timer reset behavior, Chinese step preservation, local draft/source persistence, and actual Vision OCR of a generated printed fixture.

Maestro flows in `.maestro/` cover recipe sections, seven-step cooking, pause/resume timer, thank-you keyboard/save behavior, bilingual photo import, and draft persistence after relaunch. They preserve existing app data; import runs can add test drafts.

Live backend checks: `node --test server/index.test.mjs` (six checks), `python3 scripts/security_smoke.py` (three-account RLS, private media and revocation), and `python3 scripts/import_smoke.py` (synthetic live Vertex import + rejected invalid session). Python cloud scripts require the ignored local provisioning secret file. They create only isolated synthetic accounts and remove them afterward. `.maestro/cloud-import.yaml` requires a signed-in test account and verifies native organization and upload. Do not run it against private source material.

## Design and media

Moro guidelines: https://www.figma.com/design/erBNyvjDY4X06gPxPwWnOM/MORO-brand-guidelines?node-id=3-2

The seal is exported from the supplied board. The paper food illustration is an existing AI-generated prototype asset. Young Serif is supplied under the SIL Open Font License; see `Moro/Resources/FONT-LICENSE.txt`. The current app icon is a temporary adaptation of the seal and needs the designer’s final app-icon export before distribution.

## Recipe flow verification — October 17, 2026

The native flow was exercised with separate disposable sender and recipient accounts on the test simulator, using live Moro Supabase and Vertex services:

- Typed recipe → AI organization → explicit cloud save, with original text and four cooking steps verified in the database.
- Real app-generated, email-bound gift link → recipient sign-in → acceptance → envelope/message → read-only recipe.
- Cooking next/previous through all imported steps → library photo attachment → one private thank-you → sender sees the message and downloaded photo.
- Sample cooking timer start/pause, navigation reset, and exit.
- Owner revocation, refreshing the invitation list, and recipient refresh removing the cached shared recipe.
- English/Chinese printed-photo OCR, original-source retention, and draft persistence after relaunch. New signed-in drafts retain their creating account scope.

Fixes found through these runs: independent keyboard focus per field, keyboard dismissal in account/gift forms, distinct identities for draft and saved cookbook rows, stable card accessibility labels, clear AI/cloud-save completion states, a Copy invitation link fallback, account scope on new unsynced recipes, and keeping revoked invitations out of the active list. Gift fields are locked once their link is created so the displayed recipient cannot diverge from the actual invitation.

The dedicated test device is the existing `Sidequest UI Tests` simulator; the main simulator is separate. `scripts/run_maestro.py` starts a fresh CLI process pinned to that test device and redacts credential input/link tokens from its output. Override the local UDID with `MORO_TEST_DEVICE` when needed. A long-lived Maestro MCP driver can stay bound to an earlier simulator; verify device targeting before using multiple simulators.

Reusable flows are in `.maestro/manual-create.yaml`, `.maestro/cloud-import.yaml`, `.maestro/recipient-cook.yaml`, `.maestro/cooking-timer.yaml`, and `.maestro/import.yaml`. The recipient flow requires an accepted disposable gift and the test greeting described in the flow. `scripts/prepare_native_smoke.py` prepares isolated login fixtures without sending email; `scripts/flow_test_api.py` verifies recipe, invitation-link and receipt evidence. Provisioning credentials and live invitation tokens remain in ignored `.secrets/` files. `scripts/cleanup_smoke.py` removes only reserved `@example.invalid` test identities and their recipe graphs/media.

The simulator run does not validate a physical camera/microphone, background timer alerts, arbitrary messy handwriting, or the designer’s final cooking animations. Those animations remain explicit placeholders.
