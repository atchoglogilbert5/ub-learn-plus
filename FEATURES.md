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

## Copilot V5 — Adaptive Pace & Deadlines

Implemented in `5.0.0+26` using existing V3 `Insight` / `StudyMetrics` / `effortOf` tracking without duplicating tracking stores.

| Parameter | Default | Description |
| --- | --- | --- |
| Base concept duration | 6 min | Time limit for effort `1.0`, difficulty `1.0` at Normal pace (`10.0` weighted concepts/hour). |
| Relaxed / Slow / Normal / Fast / Intensive | `1.60×` / `1.25×` / `1.00×` / `0.78×` / `0.60×` | Time multipliers applied to every concept & worked example deadline. |
| Difficulty factor | `0.80×` – `1.85×` | Derived from math blocks, inline math, code, diagrams/figures, proof keywords, and worked examples. |
| Suggested pace increase | `≥ 115%` for 3 consecutive eligible hours | Voluntary prompt only; never auto-increases. |
| Forced pace reduction | `≤ 75%` for 3 consecutive eligible hours | Auto-downgrades by 1 level, recalculates deadlines, and locks faster levels. |
| Trust-based unlock | `≥ 95%` for 4 consecutive reliable hours | Unlocks one faster level at a time; resets below `85%`. |
| Inactivity protection | 90 s idle or focus loss | Freezes daily timer and concept countdowns behind a blocking `'Resume studying'` prompt. |
