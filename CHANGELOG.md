# Changelog

Every release keeps its APKs in `design/apk/versions/v<version>/`
(tester and admin builds), so any earlier version can be installed again.

## 1.6.2 (build 13) — 2026-12-09

**Security: AI quiz questions are checked before they are shared**
- A quiz question the AI makes for one learner is saved as "not approved". Its maker sees it at once; other learners see it only after the admin checks the answer and approves it (`node tool/quizbank.js pending | approve | reject`). Nobody can slip a question with a wrong answer to other learners any more.
- Needs the new `firestore.rules` deployed (`firebase deploy --only firestore:rules`). Approve the existing questions first, or they stop being shared.
- Older app versions keep working with the new rules (they use the lesson's own questions and fresh AI questions).

## 1.6.1 (build 12) — 2026-12-09

**Interview prep**
- New notice at the top of interview prep (every field and every job): the questions are predicted from research on the internet, not confirmed by any company, so use them for practice. Freshers are told that most questions will come from their resume and to prepare every line of it.
- The intro no longer says "most often asked"; it says "common questions".

**Design**
- Cards are flat on the grey background in the whole app: the shadow under each card looked like a grey line below it (tester report).

## 1.6.0 (build 11) — 2026-12-09

**New logo and opening animation**
- New brand mark "Shift": a circle split into a blue half and a yellow half, shifted like a mechanism in motion (app colours #2456F5 and #F2A900 on ink).
- New launcher icon (normal and adaptive/themed icon) and the logo in the login header, where the two halves slide into place.
- Opening animation (about 2 s) while the app connects: the halves glide in with their holes out of line, slide so the holes line up, a dowel pin seats, and a socket-head bolt turns into its counterbore (cross-section view). With "reduce motion" on, the logo shows without movement.
- The system launch screen is now plain ink, so nothing jumps before the animation (Android 12+ shows no icon there).

## 1.5.0 (build 10) — 2026-12-09

**New course: Production & quality engineer (13 modules, Mechanical)**
- Casting, forging and forming · Plastic moulding and 3D printing · Machining in production · Welding in production
- Measuring instruments and calibration · MSA (GR&R) · SPC and Cp/Cpk
- APQP and PPAP · 8D and root cause · Lean (takt time, line balancing) · 5S, kaizen, poka-yoke, SMED · Maintenance, TPM and OEE · Part costing
- Every module has worked examples, a checklist and a quiz; standards (ISO, AIAG, IATF) are in Study more.

**Mechanical design engineer: 6 new modules (11–16)**
- Tolerance stack-up · Strength checks (von Mises, fatigue, buckling) · Bolted and welded joints (preload, torque table, weld size)
- Why parts fail (fracture faces, galvanic corrosion, wear) · Vibration basics (natural frequency, isolation, balancing) · Design review, DFMEA and release

Topics chosen by comparing our content with two field manuals; written in our own words, with every number recalculated (four errors found in the books were not carried over).

**Design**
- Mechanical/Electrical screens: each course is a coloured card with progress and a Start / Continue button; BOP families and calculators are shown two per row.

**Fixes from tester reports (11)**
- Free-body diagram: three modes (Real situation with the box really sliding, Step by step, full diagram with a pull-vs-friction meter).
- New formula animations for W = m × g and F(lift) = m × (g + a).
- A one-time hint points to the "See animation" button.
- End mills: all seven cutter types in one picture above the table.
- Gearbox, gears, chain and belt calculators say whether the ratio is a reduction (output slower, more torque) or a speed increase.
- Jobs filters: search box in long lists (skills, software…).
- Drawing captions are shown point by point instead of one long sentence (whole app).
- AI tutor: answers about the page it was opened from (a "simple words" question on Transition fits no longer drifts to another topic).

## 1.4.4 (build 9) — 2026-12-08

**Fixes from tester reports (4)**
- Solenoid valve: new "Inside view" in the animation. It shows the valve cut open: the coil, plunger, spool with its lands, the spring, and air moving through the open passages (blue = supply, grey = exhaust) for every type (2/2, 3/2, 5/2, 5/3). The page also explains step by step what happens inside when the coil switches on and off.
- Part pages: an "Ask AI" button. The AI has read the part's page, so you can ask "how does it work" or "how do I choose one".
- Drilling, reaming, tapping: rewritten to explain the difference between the three, with a comparison table and examples.
- Ra ≈ f² ÷ (32 × r): the formula sheet now starts with "What is this?", explaining surface roughness in plain words.

## 1.4.3 (build 8) — 2026-12-08

**Interview preparation (new)**
- Every job in the Jobs tab has a "Prepare for this job" button. It opens a course for that job:
  - what the company does and a hint for "Why do you want to join us?"
  - how the interview usually goes (rounds)
  - topics to revise first, and a 1-day / 3-day / 7-day study plan
  - likely questions with model answers, marked High / Medium / Low; tick the ones you can answer
- Questions come from three places, each marked: reported by candidates (Glassdoor, AmbitionBox), from the job post's skills and software, and common for that type of job.
- Company research was added for 76 jobs. Jobs from recruitment agencies, and small companies with little public information, say so and use the job post and the role questions.
- Home has a new "Interview prep" button with question banks for 9 types of job (PLC, SPM, fixture, mechanical design, CNC operator, CNC programmer, production, maintenance, electrical design) plus HR questions.

**Fixes from tester reports (19)**
- Formula animations: a hint "Change the values below to see the effect" until you touch a value; when paused, the picture stays still and a note explains it. Part animations also stay still when paused.
- J = m × r²: the weights now grow with the mass and show it in kg.
- P = T × n ÷ 9550: the turning arrow has a clear arrow head.
- GD&T position: proper dimension lines, datum tags B and C.
- Home: "Your path" card removed.
- Jobs: the skill picker sheet is full width.
- AI tutor: an answer that is cut off is retried, and you are told if it is still incomplete.
- Quiz: starts faster (does not wait for new AI questions when enough are saved).
- "Builds on" box in a chapter shows the course name for chapters from another course, and explains why to read them.
- Part pages start with a definition ("What is it?") for all 36 parts.
- "See animation" for the solenoid valve and hydraulic formulas: v ≈ Q ÷ A, F = p × π × D² ÷ 40, pull force, v = Q ÷ (6 × A), P = p × Q ÷ (600 × η).
- Selecting the right material: rewritten in plain words for freshers; grade names and standards moved to Study more, with a page explaining what a grade name means.
- Welding: the weld symbol walk-through is now in the Welding section too.
- Milling, Study more: types of end mill with a step-by-step drawing.
- Drilling, reaming, tapping, Study more: what a tap drill hole is, ways to tap a hole, rules for tapped holes, with a step-by-step drawing.
- Poka-yoke explained in detail (prevention and detection, three kinds of check, design rules) with a fixture drawing.
- Content rules for future lessons are in CONTENT_RULES.md.

## 1.4.2 (build 7) — 2026-12-07

**Fixes from tester reports**
- v = ωr (belt and pulley): the big pulley no longer runs into the text under the picture.
- J = m × r²: the disc now keeps turning. It speeds up from rest with the same torque, then keeps the speed it reached; Pause and Reset work as before.
- Slider values in lesson animations (for example 1.0 m/s²) stay on one line instead of breaking in two.
- The report about 7400 rpm being cut off in a formula sheet was already fixed in an earlier version (checked again).

## 1.4.1 (build 6) — 2026-12-07

**Jobs**
- The Jobs tab now lists jobs by the date they were posted on LinkedIn or Naukri, newest first. Jobs without a post date use the day they were added.
- Jobs from Naukri are now added along with LinkedIn (no app change needed; they come from the server).

## 1.4.0 (build 5) — 2026-12-07

**Real photos in the lessons and parts**
- 63 real photos, all from Wikimedia Commons under free licences. They are bundled in the app, so they work offline.
- Under each photo there is a short caption and a credit line (author and licence). Tap a photo to open it full screen and zoom in.
- 32 parts have a photo on their page, for example MCB, MPCB, contactor, sensors, VFD, PLC, gears, bearings, linear guides, ball screw and cylinders.
- 31 lesson sections have a photo:
  - Materials: steel, stainless steel, aluminium, plastics
  - Fabrication: press brake bending, welding, steel sections
  - Machining: turning, milling, drilling, grinding
  - Cutting: laser, plasma, waterjet
  - Surface treatment, tensile test, hardness test
  - Electronic components, megger, lock-out tag-out, multimeter, clamp meter
  - Control panel, motor cutaway, automated line, pressure gauge
- Captions are also in Hindi.
- Full credits are in `assets/photos/CREDITS.md`.
- No good free photo was found yet for the timer relay, push button, ultrasonic sensor, FRL unit, heat treatment and motor rating plate, so these have no photo for now.

## 1.3.0 (build 4) — 2026-12-07

**Electrical courses rebuilt to the same depth as Mechanical**
- Electrical basics (8 chapters) and Automation electrical (10 chapters) rewritten. They now have:
  - more sections, with worked examples
  - formulas with the meaning of every symbol
  - 4–5 quiz questions per chapter
- New chapters with full lessons:
  - Reversing starter with interlocks
  - Timer relays (on-delay and off-delay)
  - Star-delta starting
  - Projects: ventilation fan with run-on, freight lift, borewell pump.
- All 10 Automation electrical chapters are now free, like the mechanical courses.
- 60 new "Study more" pages. Every electrical section now has at least one.
- 21 electrical formulas have a "See animation" view with live inputs, including:
  - Ohm's law, power, I² × R heat, wire resistance and kWh
  - series and parallel resistance, voltage divider
  - RMS and peak voltage, √3 line voltage, 3-phase power, motor current
  - synchronous speed, slip, RC time constant
  - star-delta current, frequency and period, 4–20 mA, cable voltage drop
- New interactive starter animation for DOL, reversing and star-delta. Press START, STOP, REVERSE or trip the overload, and watch the control rungs, the contactors, the motor speed and the current.

**Electrical calculators (11 new)**
- Motor current and protection: full-load current, MPCB range, AC-3 contactor size, starting current, torque.
- Cable voltage drop, 24 V DC power supply sizing, 4–20 mA scaling, PT100, encoder resolution.
- Star-delta sizing, VFD speed and torque, transformer fault level, power factor correction, energy cost.
- The motor current calculator starts with the same 2.2 kW plate as the lesson (4.6 A). Where two MPCB ranges overlap it picks the one that leaves 10 % of the dial above the setting (4.5–6.3 A).

**Tables**
- Tables with 4 or more columns scroll sideways on small phones instead of breaking words letter by letter.
- These have their own "Electrical sizing" section on the Calculate tab and on the Electrical page. The matching parts open them too.

**Parts**
- All 24 electrical parts now have formulas, and most have a calculator.
- All 36 "In plain words" texts were rewritten by hand in plain, professional English.
- "Letter on drawings: Q or F" replaces the bare symbol letters.
- New "Short forms on this page" box (FLC, PELV, IΔn, AC-3, PNP and more).
- Formula notation is the same everywhere: T(out) instead of T_out.
- Model rows that are only a series now say so.

**Fact-check fixes (all 20 items in design/review/fact_check.md)**
- RCCB trip time, ISO 2768-m, overhung-load factors, EN8 strengths, dowel pins, ISO weld symbols, 8.8 bolt loads above M16, linear guide friction, EN24 hardness, Brinell limit and more.
- DOL lesson: MPCB *or* fuses + overload relay, matching the drawing.
- Insulation: at least 1 MΩ at 500 V DC.
- VFD lessons now warn about motor cooling at low speed.

## 1.2.0 (build 3) — 2026-12-07

**AI tutor gives correct, field-specific answers**
- The tutor now knows it is teaching Indian machine building and automation, with a glossary of the abbreviations used here (BOP = bought-out part, not "balance of plant"; BOM, SPM, FRL, MMC, HAZ, PCD and about 70 more).
- Every question is answered from the app's own checked lessons, Study more pages and parts first: the closest matching text is sent along with the question.
- Stricter rules: say "not sure" instead of guessing, never invent part numbers, standards or values, check every calculation. Lower creativity setting for steadier answers.
- AI quiz questions follow the same rules and must come from the chapter.

**Parts**
- "5/2 solenoid valve" is now **Solenoid valve**, covering 2/2, 3/2 NC/NO, 5/2 single and double, and 5/3; direct-acting vs pilot-operated; where each is used. New animation: pick a valve type, switch the coil and watch the ISO symbol boxes slide under the ports.
- **FRL unit** has an animation: filter bowl collecting water (with a drain button), regulator knob, spring and gauge (set the pressure), lubricator drops.
- Timing belt and chain: the animation shows input and output speed and torque; new formulas and calculator outputs for output speed and torque.

**Drawings and diagrams**
- Tap drill / clearance / counterbore table now covers M1 to M20.
- Dimension numbers sit above the dimension line (no white box hiding the highlight).
- The Ø24 H7 callout uses a bent leader with a horizontal landing.
- Feature control frame: labels for symbol, tolerance, modifier and datums always shown.
- Projection views: the eye is drawn upright, facing you; only its pupil turns.

**Fixes**
- Formula sheets: the keyboard no longer covers the value you are typing.

## 1.1.0 (build 2) — 2026-12-07

Mechanical course reworked so it reads like a book, with a clear flow between chapters.

**Reading flow**
- Every lesson now opens with a **Builds on** card: the earlier chapters it uses, each with the idea it borrows. Tap one to go back and read it first.
- Every lesson ends with an **Up next** card that opens the next chapter of the course.
- The **In this chapter** list is now tappable: it jumps straight to that subtopic.

**New diagrams (step by step, with Previous / Next)**
- Sample engineering drawing at the top of Module 5: views, dimensions, tolerances, centre lines, hidden lines, title block, projection symbol.
- Section view (outside view vs section A–A).
- Flat pattern: a U-channel folding and unfolding, with a slider.
- Weld symbol, read part by part; the four weld joints (butt, T, lap, corner).
- Feature control frame, read box by box.
- DXF layers (cut, bend, notes).
- Structural sections: SHS, RHS, angle, channel, I-beam, aluminium profile.

**Content**
- Welding: what welding is, key terms (weld pool, filler, HAZ, distortion), the processes (MIG/MAG, TIG, stick, spot, laser) with their uses, ISO 4063 process numbers and common defects.
- Structural sections: Indian standards (IS 4923, IS 808, IS 2062), materials, stock lengths; aluminium profile series, slot sizes and MISUMI part numbers (HFS5-2020, HFS6-3030, HFS8-4040) and how to order them.
- Drawing callouts rewritten for freshers; flat pattern explained before the formula; tap drill worked example (M8).
- New section "What a DXF file is" before the DXF rules.
- GD&T part 1 now starts with "The building blocks of GD&T" (feature, tolerance zone, datum, frame, the five families) and features of size.
- Surface and heat treatment, and material comparison, are now tables.

**Fixes**
- Milling animation: a real end mill on a spindle; the job and table move, and the cut step is shown where the cutter has passed.
- Projection views: an eye shows where you stand for each view.
- Surface roughness (Ra) animation: grooves now point the right way and no longer run into the caption.
- Formula input fields: the unit no longer covers the number.

## 1.0.0 (build 1)

First tester release: electrical, automation and mechanical courses, quizzes with the shared question bank, Study more pages, formula animations, Jobs tab.
