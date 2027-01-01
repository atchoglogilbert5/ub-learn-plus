# Copilot (formerly UB Learn Plus)

One Flutter learning app: theory to read, and online tests on it.

## Version roadmap

| Major version | Main focus |
| --- | --- |
| **v3** | **Statistics & learning analytics** — deeper progress and performance tracking, visual statistics, and learning forecasts. |
| **v4** | **AI-assisted learning** — integrated AI support for explaining and expanding theory directly in the learning app. |

### v4 — Just-in-time content generation

Instead of generating excessively detailed learning material upfront:

- Initially generate concise, essential theory.
- Study and identify actual knowledge gaps.
- Expand only the concepts that require further explanation, directly within Copilot.
- Permanently retain the additional theory.

This reduces initial AI usage, unnecessary reading, content preparation time, and context switching.

In the Windows app every concept that is to check has four buttons: **+ Example**, **+ Diagram**, **+ Theory** and **Ask AI**. They write with Codex (your own ChatGPT sign-in) or, near its limit, with a local Ollama model. Nothing is added before you press **Keep**; kept additions are synced with the private progress repository and shown on the phone too.

The statistics show two targets for every hour and compare them with the median of similar hours: **study activity** (study time / time) and **learning efficiency** (concepts / study time).

**Generate what is necessary initially. Expand what is necessary individually.**

| Folder | What it is |
| --- | --- |
| `apps/ub_learn_plus` | **Copilot**, the theory reader (published) |
| `packages/ub_ui` | Shared widgets, such as text with maths, and the fonts STIX Two Text (maths and text) and JetBrains Mono (code) |
| `packages/ub_content` | Courses, theory, exercises, glossary, solutions and pictures used by the app |

The app loads content with `import 'package:ub_content/ub_content.dart';`. Each course has its own folder in `packages/ub_content/lib/src/` and a picture in `packages/ub_content/assets/courses/`; add new courses to `courses.dart`. Write maths in any text between dollar signs in a raw string, such as `r'The map $f_{A}(x)=Ax$'`. Changes to the reader or shared packages build the reader.

## Copilot
A standalone, blue-themed Flutter theory reader. Includes 63 theory sections covering Mathematik I Übungsblätter 1–10, 24 on functional programming in Haskell covering Übungsblätter 1–5, 44 on Formal Logic exercise sheets 1–11, 15 on databases (E-R model, relational algebra, SQL) covering Heimübungen 1–4, and general theory for Business Administration (Betriebswirtschaftslehre) and Economics (Volkswirtschaftslehre). The circular reading progress stays visible as content scrolls.

The home page groups the courses by status (`apps/ub_learn_plus/lib/status.dart`):

| Status | Meaning |
| --- | --- |
| Active | **Start reading** was pressed on the reading page. Nothing else makes a course active |
| Available | Has content, but was not started. The card shows an icon with "Not started". The script can be read, but no progress is stored and tests stay closed until **Start reading** is pressed |
| Completed | Started, read to the end, all sheet tests and the final test passed |
| Upcoming | Has no content yet |

Only active cards list Reading, Section tests and Final test, with a green check for every part that is done. In an exercise course the first part is Concepts: every numbered concept of the theory (a title with text directly below it) and every worked example has a dot (`ClarityDot` in `unclear.dart`) that marks it as not clear or clear, and the share of marked ones, green or red, is the progress. A concept that is scrolled past without a mark becomes not clear by itself; a jump from the contents marks nothing. The titles of the lessons (1.1, 1.2) and titles with other titles below them have none (`courseShare` in `progress.dart`). The number in the circle at the top of the script is the same share. The ring goes to the furthest mark (`reachOf`): clear is green, not clear red, everything else on the way blue, and the rest faded. The white line across the ring is the place on the screen and moves while reading. Beside the circle stands how many tests of the sheets are passed, and whether the final test is (`TestStatus`). The button at the top right shows the search (`more_button.dart`). A tap on the circle opens the contents (`contents.dart`). They have every sheet with its lessons, concepts, worked examples and its test, each one with its state and a way to it, and how many are left to check. In a lecture it is Reading, the place in the text. It has its progress bar and percentage below it, Section tests how many are passed (3/5) and one box per test: its number, or a check once it is passed. The box of a running test fills up with the answered questions, and later keeps the best result; the bar at the bottom of the page names the running test of the last course (Sheet 1 test: 17 of 32 done). Bar and boxes are blue on the way and green when that part is done; the final test is faded until it is passed. Completed cards show one green check, upcoming cards only picture and title.  All cards and all pictures have the same height. Tapping a course opens its script. Holding the progress circle opens a popup with its looks (`progress_circle.dart`); the choice is kept on the phone. Going to a test does not move the reading position.

The three main pages lie side by side (`home.dart`): Courses, Read and Statistics. A swipe or the bar at the bottom (`bottom_nav.dart`) leads from one to the other, and the word stands only at the page that is open. Read is the home page: the app begins in the last book, and Back leads there. Before the first book it begins with the courses. The book keeps its place while another page is open, and its time does not count then. Pages behind a link (a lesson, the contents, the search) cover the whole screen and have an arrow.

A running clock shows the time of learning today on the home page, in the scripts, in the editor and in the statistics (`LearnClock` in `usage.dart`). Below it stand the minutes of the current hour of the clock, from 14:00 to 15:00 for example (`42 / 60 min`). Once a day at the usual hour Android shows a reminder, unless something was learned that day (`reminder.dart`). The time of today also stands in the notification bar until midnight. Android 16 can show it as a small label beside the clock (a Live Update).

The statistics (`stats.dart`) show the hours of today and of every day before it: the arrows, a swipe, the calendar or a tap on a day of the week or month lead there. Every hour is stored in the same file as the progress. Below the points stand five names, and the page shows one of them at a time: **Today**, **Times** and **Drops** (the performance, see below), **Analytics** (the checks a day and an hour in large figures, the forecast with its methods, and the days for each book) and **Data** (the hours of the day, the week and the month). The forecast (`forecast.dart`) tells the day on which every concept and worked example of all courses will be checked: what is left, divided by the checks a day. The three methods stand directly below the day that they calculate, only as diagrams, without formulas (`maths.dart`): exponential smoothing for the checks a day (a day counts half as much for every ten days that it lies back), linear regression for the checks an hour, and a Monte Carlo simulation of 1,000 futures for the range of the date.

The names stay at the top while the page scrolls, and the running clock is visible on all of them.

**Performance** (`performance*.dart`, `effort.dart`) is the learning work of one hour of the clock, divided by one hour. An hour without work has the value 0, which says nothing about how well someone thinks. Work is a concept or worked example that became green, a page of a lecture that was read, or an answer in a test. It is counted in average concepts: the length of the text, the kind of the question and the minutes of a program decide how much a task counts, and every task counts once a day. The time of learning is stored separately.

- **Normal**: the median of the last 40 full hours. An hour is a drop below 70 % of it and below the usual spread (MAD), and a peak above 130 % and above the spread. Hours with little learning, free time, and breaks at a usual time or with a known reason are never a drop.
- **Activities**: on the page one tap says what someone is doing (eating, working, a break, outside, sleeping, other things), and another tap ends it. Nobody has to. The exact times stand below the hours of the day.
- **Messages** (`performance_watch.dart`) are ordinary Android notifications: a drop with its likely causes, a longer pause after the app was closed, a weak hour that is expected, and the question what helped once the performance is back. There are at most three warnings and three questions a day with two hours between them, and the locked screen hides their text if the phone is set up that way.
- **Prediction** (`performance_model.dart`): a logistic regression with the time of the day, the hours of learning and the hours without learning. It is trained again from the stored hours each time and is checked only on hours that came later; without an advantage over a guess it sends no message. The likely causes start with hunger and other things and change with the answers. What helps is ranked by how fast the performance came back.

The performance, the answers and the activities are stored on the phone and in the private progress repository, which the app checks to be private before every synchronization. The build stops if such a file is ever added to this public repository.

Pulling down at the top of any page moves the whole page down like a sheet of paper and synchronizes the progress (`github_refresh.dart`). Behind it an animated cover appears, there is no loading circle. Every cover (`pull_covers.dart`) shows computer science and business at the same time. They take turns in random order, and each one shows before one repeats. The synchronization at the start of the app shows a cover, too.

Progress is persisted only in GitHub; the app holds an in-memory session view. The former SQLite database and progress preferences are imported and removed only after successful cloud synchronization. Highlights stay in preferences.

Lesson prose always uses its normal text colour. Only clickable glossary definitions use the original blue, without underlines or italics. Titles are not underlined either. No red sentence highlighting is applied. Inline test panels are unchanged. Glossaries contain only technical words, no everyday words such as "conclusion". Program code has its own colours (`packages/ub_ui/lib/src/tones.dart`).

The general theory comes first. It has numbered titles (3.1.1, 3.1.2) where a lesson has several topics. A title has either text or other titles directly below it, never both. When a text gets a title of its own later, all marks are kept (`withConcepts` in `unclear.dart`). Every concept is explained only once in a course. When a repeated one is taken out, the others keep the ids under which their marks are stored: `{h7}` behind a title and `~12` in a line of its own (`parseBlocks`). Its length goes into `removed_lengths.dart`, so that the stored reading places stay the same. The **Worked example** follows with its solution. It has the same parts and data types as the original task and only other values. The original task itself is not in the text to read: it is the test at the end of the sheet. Above each question stands the name of its exercise (Aufgabe 2 (3)), and a tap on it shows the original text in English and German, with the part of the question standing out (`OriginalLink`). Formal Logic does not contain the text of its sheets: its tasks have own words with the same maths, and the name opens the official PDF.

Every course with theory has a `Script` in `packages/ub_content`. New lessons are written as plain text, see `functional_programming/blatt_1.dart` and `parseBlocks`. `python3 packages/ub_content/tool/check_haskell.py` compiles and runs all Haskell examples (needs GHC). `python3 packages/ub_content/tool/check_databases.py` runs all SQL examples in SQLite, calculates every formula of relational algebra and compares the results with the tables in the text (needs only Python).

The databases course uses two more notations: E-R diagrams are written as plain text in a block that starts with ` ```er ` (see `diagram.dart`) and are drawn by `diagram_view.dart`, and relational algebra stands between ⟦ and ⟧ (see `relational.dart`).

Drawings stand in the `figures.dart` of each course (`bwl_figures.dart` and `vwl_figures.dart` in `economics`). The key of a drawing is the id of the block behind which it is shown. Put it together from the parts in `figure_kinds.dart` (graphs, trees, charts, tables, mappings) or from single lines and shapes (`figure.dart`); it is 350 wide and is scaled to the width of the text. `figures_test.dart` measures every text in the drawings: none may leave the drawing, cover another one, be crossed by a line or be larger than its box. A tap on a drawing opens it larger.

Test questions can have a drawing too: the line `@ name` in a question shows the drawing with that name from `tests/figures.dart`. It may only show what the question already says, never the answer. After the answer the test shows the drawing of the practice or lesson that explains it (`figureOf`), each one only once per test.

### Online tests
The tests are part of the script: one at the end of each sheet (unit, lecture), and the final test at the very end. A course is completed only when three things are done: reading, all sheet tests and the final test. Mathematics I counts as read, its tests are open.

| | Section test | Final test |
|---|---|---|
| Questions | Courses with exercise sheets: the original sheet, at least one question for every part of every Aufgabe, in the order of the sheet, and always all of them. Courses without sheets: up to 3 questions for every lesson | Courses with sheets: the same number of tasks from every Aufgabe of all sheets, at least 40. Courses without: 30, spread evenly over all sections |
| Needed to pass | 75% | 70% |
| Time | 45 seconds for each task of the sheet, 30 for every other question. The clock stops while an explanation is shown | The same, without a pause |
| When the time is up | The test is handed in as it is, and is passed or not | The same |
| Links | Before the answer, every question leads to the title of the general theory that helps | The same |
| Explanations | After each question | None |
| Opens | After **Start reading**. In a course with sheets, all concepts and worked examples of the sheet must be green too | After all sheet tests are passed |

No test needs paper. Below a question about a logical formula stands its truth table to fill in by tapping (`truth_table.dart` reads the formulas from the question), and every question has a notepad to write on with a finger (`pads.dart`). After the check the table shows the right values. Below the text of every question, the box **Theory that helps** leads to the title of the general theory for it. After the check it is gone, and only the explanation stands above the button.

A test has three moments. The start shows the score of the last attempt as a line with a flag at the number that is needed to pass (`ScoreLine` in `tests.dart`). Then come the questions. The end shows the new score on the same line, and nothing behind it. The last result of every exercise (`ExerciseResult` in `progress.dart`) is kept too and stands beside the number of the exercise in the script. The red **End test** button ends a running test at once; open questions count as wrong, and the score counts like any other.

The test of a sheet opens when all its concepts and worked examples are green (`conceptsIn` in `progress.dart`). Until then it shows how many are green. A running test goes on, even if one of them turns red. Units and lectures have no such condition.

Attempts are not limited and the best score counts. It is stored on the scale of the first version (8 and 20 questions), so that results of all devices stay comparable. A running test is kept when the reader scrolls on or leaves the app. The rules are in `apps/ub_learn_plus/lib/progress.dart`. The questions are in `packages/ub_content/lib/src/tests/`, one file per course; `questions.dart` there explains the format. Mathematics I, Functional Programming and Formal Logic have no questions on general theory. Each task names its part of the Aufgabe and the title of the theory that helps, which can stand in another lesson (`# 1.2 (3) > 1.1.4`). The app shows the first above the question (Aufgabe 2 (3)) and the second in the box below it. `questions_test.dart` fails if a part of a sheet has no task, if the tasks are not in the order of the sheet, or if a task has no title. Programs like the ones on the sheets, to practise in the text, stand in `functional_programming_programs.dart`.

## Menu of a script
The button with three vertical dots at the top right opens a menu below it (`more_button.dart`): the search, **Auto red** (a concept that is scrolled past without a mark becomes red; off at first) and **Auto scroll** (`auto_scroll.dart`). There the text moves up by itself. A small bar at the bottom has the speed, from 0.5× to 4×, a pause and a cross. A finger on the text holds it, scrolling by hand works as always, and an open test pauses it. What passes without a mark becomes not clear, as with scrolling by hand. Meanwhile the screen of the phone stays on: `native/MainActivity.kt`, which the workflow copies into the Android project.

## Search
**Search** in the menu of every script opens the search (`search.dart`). It suggests names while typing, in English or German, and never shows a definition: every title of the script and every technical word of the glossary (`concepts` and `suggest` in `script.dart`). The German names are the ones that stand in brackets in the text. The line in front of a name has the colour of its mark. A tap opens the place, and Back leads to the text that was read before.

## Windows workspace (4.1)

- Use the hamburger menu to open Courses, Read, Statistics, or the editable university timetable. The left panel places AI quotas above the scrollable assignment list and study statistics. Course overview and Contents share compact attached tabs on the right.
- The university schedule is local and editable; the initial timetable is a draft and unconfirmed deadlines have no date. Open the schedule to correct or add dates.
- The daily timer starts on an explicit keyboard, mouse-click or scroll interaction in the foreground and pauses after 90 seconds of inactivity or focus loss.
- AI action buttons sit next to the concept check marker on Windows. The existing Keep / Discard review and persisted additions are unchanged. After a successful request the action button shows an estimated 5-hour quota change (weekly in its tooltip); N/A means no newer comparable provider sample was observed. Local model responses use no cloud quota.

## Windows download

Download the Windows x64 ZIP from the [Windows releases](../../releases?q=Windows). Extract the entire archive and open `Copilot.exe`. The DLLs and data folder must stay beside the executable. Sign in with the GitHub device-code flow to sync with the same private progress repository as Android. Android system notifications and legacy Android SQLite migration are not available on Windows; the learning and performance statistics remain available.

To build on Windows, install Flutter and Visual Studio with Desktop development with C++, then in `apps/ub_learn_plus` run `flutter create --no-pub --platforms=windows --org com.ub --project-name ub_learn_plus .`, followed by `flutter pub get` and `flutter build windows --release`. CI applies the Copilot executable and product branding.

## Android download
Every push to `main` is a release and needs a new version: raise `version` in `apps/ub_learn_plus/pubspec.yaml` and `appVersion` in `home.dart`, which the home page shows above the credit. A small fix raises the last number, a new feature the middle one.

Open [Releases](../../releases) and select the newest UB-Read.apk. It is made for 64-bit phones, which are nearly all phones since about 2017. Only if a phone refuses it, take UB-Read-all-phones.apk from the same release: it runs on every processor, but is almost three times as large. Both update the same app.

Every push that changes the reader or the shared content triggers the build and widget tests. Main-branch builds publish a GitHub release only after an APK is signed and verified with the permanent release keystore. The reader installs separately from the older UB Learn App (com.ub.sololearn), using application ID com.ub.ub_learn_plus.

## Permanent Android signing
Configure these repository Actions secrets before publishing:

- `ANDROID_KEYSTORE_BASE64`: Base64-encoded Android release keystore (`.jks` or `.p12`).
- `ANDROID_KEYSTORE_PASSWORD`: password for the keystore.
- `ANDROID_KEY_ALIAS`: signing key alias.
- `ANDROID_KEY_PASSWORD`: password for the signing key.

Keep the same signing keystore and alias for future releases. The workflow decodes the keystore into a temporary runner file, signs the APK, verifies its certificate, and deletes the temporary file. The private key is never included in the repository or downloadable APK. Missing signing secrets stop the main build before publication. Previously installed previews signed with a different debug key cannot be updated in place; back up any data first, then uninstall the preview and install the new signed APK once.

## Run locally
In `apps/ub_learn_plus`, create the missing Android files with `flutter create --platforms=android --org com.ub --project-name ub_learn_plus .` and delete the generated `test/widget_test.dart`. Then run `flutter pub get`, `flutter test` and `flutter run`.

### GitHub progress sync

With UB_AUTH_ORIGIN configured, the GitHub button on the home page opens a popup whose sign-in button opens GitHub in the browser and returns to Android after approval. The Cloudflare Worker exchanges the code and refreshes the session. Keep GITHUB_CLIENT_SECRET only in Worker secrets. Set AUTH_ORIGIN to the HTTPS Worker origin without a trailing slash and register that origin plus /callback in the GitHub App. Match the Worker GITHUB_CLIENT_ID with the Android build. Set the Actions variable UB_AUTH_ORIGIN to the same origin after deploying the Worker. Without that variable the app uses GitHub App OAuth device authorization. Users sign in on github.com using a one-time device code, not a personal access token. The authorized session is stored in secure Android storage and refreshed automatically. No client secret is needed.

One-time setup by the owner (AG5):
1. Create a **private**, initialized repository named `atchoglogilbert5/ub-learn-plus-progress`. The app uses that dedicated repository for `learn-plus-progress.json`; the public source repo and unrelated apps are not used for personal progress.
2. Register a GitHub App in [developer settings](https://github.com/settings/apps/new), enable Device Flow and expiring user access tokens, disable webhooks, and grant repository Contents read/write and Metadata read permission. Install it **only** on the private progress repository.
3. The registered Learn Plus GitHub App's public Client ID is configured in `github_oauth.dart`. For a replacement registration, override it with the repository Actions variable `UB_GITHUB_CLIENT_ID` or pass `--dart-define=UB_GITHUB_CLIENT_ID=...` when building locally. No client secret, private key or personal token is embedded.

The file contains course status, explicit started flag, reading position and completion, best sheet test scores, best final test score, running attempts and the last result of every test. The app syncs on startup/resume, every two minutes while running, within eight seconds of a progress change, and on pull-to-refresh. Reading positions, running attempts and results merge by last change timestamp; started/completed flags and best scores never regress. Reading stored under a smaller `reset` number than `readingReset` in `github_progress.dart` is ignored; that is how all reading was set back with 2.9. The SQLite dependency is used solely to migrate old data, and the old database is deleted only after a successful sync. No ongoing progress is persisted locally and offline unsynced progress may be lost when the app closes. Existing progress in the previous repository is not automatically transferred; an authorized one-time migration can copy the Learn Plus progress file without touching unrelated data.
