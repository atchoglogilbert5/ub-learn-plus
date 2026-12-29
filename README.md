# UB Read and UB Quiz

Two Flutter apps that share the same courses.

| Folder | What it is |
| --- | --- |
| `apps/ub_learn_plus` | **UB Read**, the theory reader (published) |
| `apps/ub_learn_plus_quiz` | **UB Quiz** (skeleton, not published yet) |
| `packages/ub_ui` | Shared widgets, such as text with maths, and the font STIX Two Text |
| `packages/ub_content` | Courses, theory, exercises, glossary, solutions and pictures used by both |

Both apps load content with `import 'package:ub_content/ub_content.dart';`. Each course has its own folder in `packages/ub_content/lib/src/` and a picture in `packages/ub_content/assets/courses/`; add new courses to `courses.dart`. Write maths in any text between dollar signs in a raw string, such as `r'The map $f_{A}(x)=Ax$'`. Changing one app builds only that app. Changing the shared content builds both.

## UB Read
A standalone, blue-themed Flutter theory reader. Includes 63 theory sections covering Mathematik I Übungsblätter 1–10, and 44 theory sections covering Formal Logic exercise sheets 1–11, with 88 independently written worked examples. Formal Logic is aligned to the [official exercise sheets](https://www.math.uni-bielefeld.de/~frettloe/teach/logik26.html) but does not include solutions to assessed exercises. Each course has independent saved reading progress and highlights. The circular reading progress stays visible as content scrolls. No quizzes or practice tasks.

The home page lists started courses first, then the others. A course that reached 100% stays completed. Card pictures are original drawings.

## Android download
Open [Releases](../../releases) and select the newest UB-Read.apk.

Every push that changes the reader or the shared content triggers the APK build, widget tests and a GitHub release. The reader installs separately from the older UB Learn App (com.ub.sololearn), using application ID com.ub.ub_learn_plus. Preview builds use a temporary debug signing identity.

## Automatic AG5 Drive upload
Set repository Actions secrets AG5_DRIVE_CLIENT_ID, AG5_DRIVE_CLIENT_SECRET, and AG5_DRIVE_REFRESH_TOKEN. The refresh token must belong to AG5 and authorize Drive file creation. Optionally set Actions variable AG5_DRIVE_FOLDER_ID to a writable folder ID. Without these secrets, releases still work but the Drive upload is skipped.

## Run locally
In `apps/ub_learn_plus` or `apps/ub_learn_plus_quiz`, create the missing Android files with `flutter create --platforms=android --org com.ub --project-name <folder name> .` and delete the generated `test/widget_test.dart`. Then run `flutter pub get`, `flutter test` and `flutter run`.
