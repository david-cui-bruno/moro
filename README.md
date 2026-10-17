# Moro for iPhone

Native SwiftUI implementation of the family recipe prototype. Separate from Sidequest.

## Run

Requires Xcode 26.x (currently built with 26.5), iOS 18+, and XcodeGen.

```sh
xcodegen generate
open Moro.xcodeproj
```

Select the Moro scheme and an iPhone simulator, then Run. For a physical iPhone, select your signing team. Bundle identifier: `com.moro.recipes`. `project.yml` is the source for the generated Xcode project. Swift Package Manager resolves Lottie automatically.

## Working in this first build

- Cookbook with Moro seal, Young Serif titles, paper illustration, search and native tabs.
- Recipe card with Recipe / Ingredients / Tools sections, save state and editing.
- Sample envelope gift opens the recipe. No fabricated voice recording.
- Seven-step tomato egg cooking flow; timer start/pause and navigation; optional family note.
- Lottie-ready stage: add `tomato-egg-step-1.json` through `tomato-egg-step-7.json` and referenced images to app resources. Missing animations display clearly identified SF Symbol placeholders. Reduced Motion shows the initial pose. No cooking motion has been authored yet.
- Finish photo selection, native share sheet, thank-you saved locally with its photo.
- Recipe-specific local conversation records.
- VisionKit multi-page camera scanner on supported devices; PhotosPicker imports up to ten pages.
- Apple Vision accurate OCR requests English, simplified Chinese, and traditional Chinese where supported by the installed OS. Original scan and transcription are retained.
- Editable recipe review with manually arranged ingredients/tools/steps and recoverable drafts.
- SwiftData storage persists recipes, original scans, drafts, messages and photos on this device.

The fixed recipe/cooking layout uses an adaptive scrolling fallback when content or accessibility text cannot fit. Camera scanning needs a real supported device; simulator testing uses photo import.

## Not connected yet

- Supabase accounts, storage, access policies, remote messaging and family invitations.
- Vertex Gemini structuring, cloud handwriting fallback and translation. The current importer is actual on-device OCR plus manual review, not AI organization.
- Real greeting/step voice recording and playback.
- Authored cooking animations; background timer notifications; import progress recovery after process termination.
- Full app localization. Chinese recipe content is preserved, but interface strings are currently English.

No credentials are embedded, no cloud requests are made, and local messages are labeled as previews. Cloud processing approval has been recorded in the planning conversation, but provisioning and data transfer are separate implementation work. Do not reuse the Sidequest project, auth registration, or database silently.

## Checks

Four Swift Testing checks cover timer reset behavior, Chinese step preservation, local draft/source persistence, and actual Vision OCR of a generated printed fixture.

Maestro flows in `.maestro/` cover recipe sections, seven-step cooking, pause/resume timer, thank-you keyboard/save behavior, bilingual photo import, and draft persistence after relaunch. They preserve existing app data; import runs can add test drafts.

## Design and media

Moro guidelines: https://www.figma.com/design/erBNyvjDY4X06gPxPwWnOM/MORO-brand-guidelines?node-id=3-2

The seal is exported from the supplied board. The paper food illustration is an existing AI-generated prototype asset. Young Serif is supplied under the SIL Open Font License; see `Moro/Resources/FONT-LICENSE.txt`. The current app icon is a temporary adaptation of the seal and needs the designer’s final app-icon export before distribution.
