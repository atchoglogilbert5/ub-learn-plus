# UB Learn Plus (UB Read)

One Flutter learning app: theory to read, and online tests on it.

| Folder | What it is |
| --- | --- |
| `apps/ub_learn_plus` | **UB Read**, the theory reader (published) |
| `packages/ub_ui` | Shared widgets, such as text with maths, and the fonts STIX Two Text (maths and text) and JetBrains Mono (code) |
| `packages/ub_content` | Courses, theory, exercises, glossary, solutions and pictures used by the app |

The app loads content with `import 'package:ub_content/ub_content.dart';`. Each course has its own folder in `packages/ub_content/lib/src/` and a picture in `packages/ub_content/assets/courses/`; add new courses to `courses.dart`. Write maths in any text between dollar signs in a raw string, such as `r'The map $f_{A}(x)=Ax$'`. Changes to the reader or shared packages build the reader.

## UB Read
A standalone, blue-themed Flutter theory reader. Includes 63 theory sections covering Mathematik I Übungsblätter 1–10, 24 on functional programming in Haskell covering Übungsblätter 1–5, 44 on Formal Logic exercise sheets 1–11, and general theory for BWL and VWL. The circular reading progress stays visible as content scrolls.

The home page lists started courses first, then the others. Tapping a course opens its script. Each course has its own reading position and highlights. Card pictures are original drawings.

The reading page shows the status of its course (`apps/ub_learn_plus/lib/status.dart`):

| Status | Meaning |
| --- | --- |
| Immersed | Active: **Start reading** was pressed on the reading page |
| Beckoning | Can start: has content, but was not started. Looking inside stores no progress |
| Accomplished | Completed: read to the end, all sheet tests and the final test passed |
| Forthcoming | Not yet ready: has no content |

In the text of a lesson only two things have a colour: technical words with a definition are red, and the sentence to remember is yellow. Those sentences are listed in `packages/ub_content/lib/src/key_points.dart`, one per lesson. Program code has its own colours (`packages/ub_ui/lib/src/tones.dart`).

Every course with theory has a `Script` in `packages/ub_content`. New lessons are written as plain text, see `functional_programming/blatt_1.dart` and `parseBlocks`. `python3 packages/ub_content/tool/check_haskell.py` compiles and runs all Haskell examples (needs GHC).

### Online tests
The tests are part of the script: one at the end of each sheet (unit, lecture), and the final test at the very end. A course is completed only when three things are done: reading, all sheet tests and the final test. A line at the top of the script shows all three. Mathematics I counts as read, its tests are open.

| | Sheet test | Final test |
| --- | --- | --- |
| Questions | 8, drawn from the 10 or more of that sheet | 20, spread evenly over all sheets |
| To pass | 6 | 14 |
| Time | No limit | 30 minutes, the clock keeps running outside the app |
| Explanations | After each question | Only at the end |
| Opens | Always | After all sheet tests are passed |

Attempts are not limited and the best score counts. A running test is kept when the reader scrolls on or leaves the app. The rules are in `apps/ub_learn_plus/lib/progress.dart`. The questions are in `packages/ub_content/lib/src/tests/`, one file per course; `questions.dart` there explains the format.

## Android download
Open [Releases](../../releases) and select the newest UB-Read.apk.

Every push that changes the reader or the shared content triggers the APK build, widget tests and a GitHub release. The reader installs separately from the older UB Learn App (com.ub.sololearn), using application ID com.ub.ub_learn_plus. Preview builds use a temporary debug signing identity.

## Automatic AG5 Drive upload
Set repository Actions secrets AG5_DRIVE_CLIENT_ID, AG5_DRIVE_CLIENT_SECRET, and AG5_DRIVE_REFRESH_TOKEN. The refresh token must belong to AG5 and authorize Drive file creation. Optionally set Actions variable AG5_DRIVE_FOLDER_ID to a writable folder ID. Without these secrets, releases still work but the Drive upload is skipped.

## Run locally
In `apps/ub_learn_plus`, create the missing Android files with `flutter create --platforms=android --org com.ub --project-name ub_learn_plus .` and delete the generated `test/widget_test.dart`. Then run `flutter pub get`, `flutter test` and `flutter run`.
