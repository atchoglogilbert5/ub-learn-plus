# UB Learn Plus (UB Read)

One Flutter learning app. Quiz and Online Test features will be integrated into this app in the future.

| Folder | What it is |
| --- | --- |
| `apps/ub_learn_plus` | **UB Read**, the theory reader (published) |
| `packages/ub_ui` | Shared widgets, such as text with maths, and the fonts STIX Two Text (maths and text) and JetBrains Mono (code) |
| `packages/ub_content` | Courses, theory, exercises, glossary, solutions and pictures used by the app |

The app loads content with `import 'package:ub_content/ub_content.dart';`. Each course has its own folder in `packages/ub_content/lib/src/` and a picture in `packages/ub_content/assets/courses/`; add new courses to `courses.dart`. Write maths in any text between dollar signs in a raw string, such as `r'The map $f_{A}(x)=Ax$'`. Changes to the reader or shared packages build the reader.

## UB Read
A standalone, blue-themed Flutter theory reader. Includes 63 theory sections covering Mathematik I Übungsblätter 1–10, 24 on functional programming in Haskell covering Übungsblätter 1–5, 44 on Formal Logic exercise sheets 1–11, and general theory for BWL and VWL. The circular reading progress stays visible as content scrolls. No quizzes or practice tasks.

The home page lists started courses first, then the others. A course that reached 100% stays completed. Each course has its own reading position and highlights. Card pictures are original drawings.

Every course with theory has a `Script` in `packages/ub_content`. New lessons are written as plain text, see `functional_programming/blatt_1.dart` and `parseBlocks`. `python3 packages/ub_content/tool/check_haskell.py` compiles and runs all Haskell examples (needs GHC).

## Android download
Open [Releases](../../releases) and select the newest UB-Read.apk.

Every push that changes the reader or the shared content triggers the build and widget tests. Main-branch builds publish a GitHub release only after an APK is signed and verified with the permanent release keystore. The reader installs separately from the older UB Learn App (com.ub.sololearn), using application ID com.ub.ub_learn_plus.

## Permanent Android signing
Configure these repository Actions secrets before publishing:

- `ANDROID_KEYSTORE_BASE64`: Base64-encoded Android release keystore (`.jks` or `.p12`).
- `ANDROID_KEYSTORE_PASSWORD`: password for the keystore.
- `ANDROID_KEY_ALIAS`: signing key alias.
- `ANDROID_KEY_PASSWORD`: password for the signing key.

Keep the same signing keystore and alias for future releases. The workflow decodes the keystore into a temporary runner file, signs the APK, verifies its certificate, and deletes the temporary file. The private key is never included in the repository or downloadable APK. Missing signing secrets stop the main build before publication. Previously installed previews signed with a different debug key cannot be updated in place; back up any data first, then uninstall the preview and install the new signed APK once.

## Automatic AG5 Drive upload
Set repository Actions secrets AG5_DRIVE_CLIENT_ID, AG5_DRIVE_CLIENT_SECRET, and AG5_DRIVE_REFRESH_TOKEN. The refresh token must belong to AG5 and authorize Drive file creation. Optionally set Actions variable AG5_DRIVE_FOLDER_ID to a writable folder ID. Without these secrets, releases still work but the Drive upload is skipped.

## Run locally
In `apps/ub_learn_plus`, create the missing Android files with `flutter create --platforms=android --org com.ub --project-name ub_learn_plus .` and delete the generated `test/widget_test.dart`. Then run `flutter pub get`, `flutter test` and `flutter run`.
