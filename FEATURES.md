# Copilot features — v4.1

This is the numbered feature register for the Windows application. The original black-and-cyan interface remains the visual baseline.

| ID | Feature | Acceptance criteria | Status |
| --- | --- | --- | --- |
| 01 | Active study timer | Count only foreground active study. Automatically check inactivity and freeze the timer after 90 seconds. Show a persistent blocking prompt: 'Study session paused — Inactivity detected.' Resume only when the user explicitly clicks 'Resume studying'; mouse movement, focus changes, or other incidental input must not dismiss the prompt or restart the timer. Exclude paused and background time from study statistics. | Implemented in v5.0.0; verify |
| 02 | University schedule | Provide an editable weekly university timetable; verify the initial times. | Implemented; verify |
| 03 | Assignment deadlines | Show upcoming submissions and dates; allow editing. Unconfirmed deadlines must not look confirmed. | Implemented; verify |
| 04 | Fixed-height submissions | Keep the submissions area at a bounded height with independent scrolling. | Implemented; verify |
| 05 | AI usage position | Show OpenAI and Claude quota information at the top of the left sidebar. | Implemented; verify |
| 06 | Right sidebar | Merge Courses and Contents into one expandable hierarchical tree, preserving indentation and allowing multiple expanded sections. Show right-aligned difficulty-dependent study deadlines or target durations for learning units: tight/fast for simple content and slow/long for difficult theory, proofs and exercises. | Implemented in v5.0.0; verify |
| 07 | Connected tabs | Superseded for the right sidebar by the unified course/content tree in Feature 06; retain connected tabs elsewhere if applicable. | Superseded for right sidebar |
| 08 | Daily timer | Preserve the original small font; make Today noticeable with a dark-blue background and cyan text. | Implemented; verify |
| 09 | AI action positioning | Move + Example, + Diagram, + Theory and Ask AI to the left of the concept clarity control. | Implemented; verify |
| 10 | Automatic inline embedding | **Do not implement.** Preserve existing Keep/Discard review and saved additions. | Canceled by user |
| 11 | Rendering defect | Prevent erroneous grey rectangles in generated theory; verify the original reproduction. | Candidate fix; verify |
| 12 | Version indicator | Display the current version beside Copilot in the native title bar. | Implemented; verify |
| 13 | Clean Windows title bar | Keep the native Windows title bar without a menu beside the app name. | Implemented; verify |
| 14 | Sidebar layout | AI usage, fixed submissions area, then existing study statistics; use available space without unnecessary headings. | Implemented; verify |
| 15 | AI request usage estimate | After a request completes, show estimated percentage-point consumption in the AI action box; report unknown when fresh matching quota data is unavailable. Local AI consumes no cloud quota. | Implemented; verify |
| 16 | Contextual text explanation | Highlight a passage with the mouse (or existing highlight interaction), choose Explain selection, and receive an explanation specific to the surrounding passage and concept. Keep/Discard remain available; original theory is not rewritten automatically. | Implemented; verify |

Release gate: Windows analysis, relevant automated tests, release build, and publication of the ZIP containing Copilot.exe and its runtime dependencies. Visual and interactive checks on an installed Windows build remain necessary.


- [ ] **V4 — AI usage refresh:** Refresh the displayed AI usage and remaining quota after each completed AI request and when the provider quota resets. Provide a manual refresh option; distinguish estimates from provider-reported usage.

## Copilot 5.1.2 — Windows study timeline

Courses & Contents combines the expandable course tree with local completion times. Today's items show HH:mm. Other days show the date. Hover for the full timestamp. The right columns show unchecked and incorrect counts. Zero counts are hidden.

Drag the blue timestamp to move the planned position within active courses. Reset cursor returns to the automatic position. Changes to workload or target rebuild the plan. Dragging does not record work or change answers. Thin branches show hierarchy. Traveled concept segments use green for clear, red for incorrect and gray for unchecked. Section and final tests show their status and a best-score tooltip.

The left sidebar pins AI usage below the statistics. Refresh AI usage rereads local OpenAI and Claude records. Hold a pace button to accelerate. The daily timer shows seconds.

The footer assumes continuous study across active courses in tree order. It excludes available course previews. Work is estimated from V3 effort, content difficulty, elapsed study time and the existing test durations. The blue cursor advances in active study seconds. A pause shifts the projected finish when study resumes.

| Setting | Default |
| --- | --- |
| Target | 10.0 weighted concepts per hour, adjustable from 1.0 to 60.0 in 1.0 steps. Hold to accelerate or Shift-click for 0.1 |
| Concept time | 3600 seconds × workload × difficulty / target, bounded to 1–60 minutes |
| Validation | Five V3 baseline samples, then completed hours with at least 20 active minutes |
| Voluntary increase | Offer 10% more after three eligible hours at or above 115% of target |
| Forced reduction | Reduce by 20% after three eligible hours at or below 75% of target |
| Unlock | Four hours at or above 95% restore increases. Below 85% resets the counter |
| Pause | After 90 seconds of inactivity or focus loss, select Resume studying |
