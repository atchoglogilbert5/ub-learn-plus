# UB Learn Plus

A standalone, blue-themed Flutter theory reader. Includes 63 theory sections covering Mathematik I Übungsblätter 1–10. The circular reading progress stays visible as content scrolls. No quizzes or practice tasks.

The home page lists started courses first, then the others. Card pictures in assets/ are original drawings.

## Android download
Open [Releases](../../releases) and select the newest UB-Learn-Plus.apk.

Every pushed commit triggers the APK build, widget tests and a GitHub release. The reader installs separately from UB Learn, using application ID com.ub.ub_learn_plus. Preview builds use a temporary debug signing identity.

## Automatic AG5 Drive upload
Set repository Actions secrets AG5_DRIVE_CLIENT_ID, AG5_DRIVE_CLIENT_SECRET, and AG5_DRIVE_REFRESH_TOKEN. The refresh token must belong to AG5 and authorize Drive file creation. Optionally set Actions variable AG5_DRIVE_FOLDER_ID to a writable folder ID. Without these secrets, releases still work but the Drive upload is skipped.

## Run locally
From the repository root, initialize the missing Android scaffold with `flutter create --platforms=android --org com.ub --project-name ub_learn_plus .` (do not overwrite existing Dart files). Then run `flutter pub get`, `flutter test`, and `flutter run`.
