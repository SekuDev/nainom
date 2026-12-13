# nainom
Nainom - Your daily dose of care. Medi-app for filipino's

## 1.0 RC — Continuum
Android-first experimental Flutter prototype. Use fictional data only. Secure storage integration for medication records and companion notes is experimental and unverified on-device. Android reminder schedule metadata is still stored separately in local preferences. Existing plaintext test records are migrated when accessible. Do not enter real health data. TimeCore supports opt-in approximate Android schedule notifications and a diagnostic notification. Delivery is unverified and may be late or fail. Do not rely on it for real medication reminders. SafetyCore only compares exact ingredient text and cannot determine medication compatibility. Never use the app as your sole reminder or medical reference.

KnowledgeCore searches US DailyMed product labels on demand. Search text is sent to DailyMed; never enter personal information. Results are not verified for Philippine products and do not constitute clinical advice.

GitHub Actions generates Android platform files and installs the native TimeCore bridge, analyzes and tests Dart, and builds a release-mode evaluation APK. Open Actions > Flutter Android > latest successful run > Artifacts. Evaluation APKs use the generated development signing configuration, not production signing; installing another build may require uninstalling the old one, deleting local data. Do not commit health information or signing keys.

See docs/ROADMAP.md for release gates.

The label reader retrieves exact set_id matches from openFDA and links to the full DailyMed label. It is a partial US product-label reference, not individualized advice. Inventory is manually tracked with quantity, unit, refill threshold and expiry.

MotionCore includes a 44-entry interactive effect catalogue, including painter-based previews and touch adaptations; this is not full production integration or a performance certification.

Brand: original SVG, rasterized adaptive Android icon, real initialization screen, locally bundled Manrope and Plus Jakarta Sans (OFL). Run `python scripts/prepare_assets.py` with CairoSVG and fonttools installed before Flutter asset compilation; fonts are obtained from Google Fonts at build time, never from users' devices. No clinical release or production signing is claimed.

## 1.1 Continuum visual release
Dedicated 2.2-second cold-start brand sequence (skipped for reduced motion), real initialization status, orbit/particle/wave graphics, text reveal, animated reference skeletons, session-only favorites, dose-record check drawing, feedback toasts and guided walkthrough. Release-mode APK remains a personal preview with development signing, not a validated medical product. No clinical or physical device testing is claimed.

## 1.2 Continuum
Six separate vector layers assemble the original mark before the wordmark. No tagline or decorative startup copy. The global preview strip has moved to contextual guidance. DailyMed name and label indexes now have server pagination, name-type filters and persistent secure-storage-backed bookmarks; local registration links to Philippine FDA. Eleven exact ingredient pair rules reference selected US labels, not a comprehensive clinical engine. Continue using sample records. Sources: https://dailymed.nlm.nih.gov/dailymed/webservices-help/v2/drugnames_api.cfm and https://dailymed.nlm.nih.gov/dailymed/webservices-help/v2/spls_api.cfm and https://lhncbc.nlm.nih.gov/RxNav/information/FAQs.html .

Family profiles: separate local sample schedules and daily dose records, with create/edit/remove and no family reminder delivery or sharing. Medicine cabinet filters, expandable quick menu, touch tilt and reduced-motion-aware tool transitions.

## 1.3 native tools
Bundled ML Kit Latin text recognition from an image picker, no automatic medication interpretation. Separate opt-in family schedule alarms, exact-alarm permission and approximate fallback. No reminder delivery, handwriting accuracy, privacy audit or clinical certification is claimed. Native OCR uses local inference, not a cloud OCR API.

Filipino navigation and common-control localization (not a complete clinical translation); official label content stays verbatim. Selected openFDA label snapshots can be saved for offline reading with source and retrieval date, bounded to eight entries and 900 KB. Optional CI signing is configured; owner secrets are required. See docs/SIGNING.md.

Live motion additions: global shorter-transition setting, actual cabinet drag reordering, optional guide-completion confetti (not medication-related), and animated relationship lines for matched safety rules only. Native alarm schedules are reconciled on app resume. Actual production usage is tracked separately from the 44-effect demo catalogue.

## 1.4 reference-inspired native visual rebuild
The user-provided original web app informs the clinical-blue header, medicine form artwork, Kap companion, dose cards, animated progress dial, activity heatmap, searchable cabinet, and simplified Today view. See docs/REFERENCE_PORT.md. Appearance illustrations cannot identify medicine.

The reference-inspired health workspace supports separate categories for sample vitals, labs, symptoms, notes, visits, vaccinations and document locations. It stores records locally through RecordStore, supports editing/deletion, and charts comparable numeric values without diagnostic ranges. The web reference's Atkinson Hyperlegible font is now bundled alongside Jakarta headings. The original document vault, PRN calculator, secure phone-to-phone sync, and complex dosage schedules are not ported in this update.

The MotionCore gallery exposes every named preview directly, with related live screen locations. Sample Day is an isolated interactive demonstration, never persisted and never connected to reminders. Main-tab transitions retain mounted pages and do not fade to invisible. See docs/REFERENCE_PORT.md.

The 139 original guide names are provided as search shortcuts only, with no original medical instructions imported. Native medicine entries separate artwork from recorded form, reason, dose text and food notes. Family health records have separate storage keys. Manual as-needed history and allergy records do not calculate medication advice or clear interactions.

## 1.5 FluidCore
DailyMed structured XML primary reader with exact SET ID verification, openFDA fallback, source-aware offline snapshots, searchable available sections and explicit gaps. Tables/figures require the original label. FluidCore integrates clipped glass navigation, stretching gel indicator, elastic press feedback, gradient surfaces and animated reader sections. Device rendering performance and clinical coverage remain unverified.

FluidCore runtime effect: a bounded custom fragment shader on dashboard, section heroes and intro, with painter fallback; visible gel navigation and glass tool surfaces. Current numeric dose totals display actual records, not intermediate animated percentages. All boxed-warning sections stay visible during search. No framework migration or paid rendering service introduced.

## 1.6 interaction craft
Original Kap guide connects real app tools using a character that responds to selection; shared press feedback uses physical spring simulations and touch-position tilt. Hidden tabs suspend Kap animation. AGENTS.md records the reusable product design and release standard, drawing on public case studies without copying their assets or code. Physical-device performance still requires testing.

## 1.7 product craft
Restored Ask Kap; searchable tool launcher; month calendar based on current schedules; opt-in local frame timing sample. Added 889 weekly recurrence tests and 60 month-grid tests (test cases, not feature changes). Device performance and clinical reliability remain unverified.

Label reader gains exact-identity product-code and revision history endpoints, current source PDF, and a dedicated offline snapshot library. Ask Kap no longer uses an animated layout size during selection; this resolves the specific reduced-motion regression targeted by the previous failed test, pending CI verification.

## 1.8 schedule craft
User-entered 2–30-day recurrence anchored to the start date, with weekly migration compatibility, personal/family native alarm payloads and bounded calendar-day recurrence. Native scheduling attempts rollback on partial failure. Character time wheel with keyboard alternative and haptics; no automatic dose or frequency advice. Physical alarm delivery still requires verification.

Local sample-document vault: JPEG, PNG and PDF copies encrypted at rest using Android Keystore AES-GCM, per-record authenticated context, bounded size/count, private preview and deletion. PDF rendering temporarily decrypts a file into private cache; it is deleted after rendering and on startup cleanup. Screenshot protection is requested while the vault route is mounted. No independent security audit or cross-device sharing.

Portable encrypted sample-schedule transfer: Android 8+, PBKDF2-HMAC-SHA256 (600,000 rounds), random salt/nonce, authenticated AES-GCM format, explicit file picker and passphrase. Restore preview validates schedule data and allows restore only into an empty personal cabinet with personal reminders disabled. No full-device backup or clinical/security certification.

Optional Android credential app lock with a privacy overlay, disabled by default; uses system credential confirmation and does not create a custom PIN database. Shared-element medicine detail transition with original illustration; spring-simulated gel navigation that retains velocity across rapid selections. Screen lock and rendering require device tests.

## 1.9 Prism
Persistent appearance studio with 10 original palettes, five surface materials, five motion profiles and four atmospheres (1,000 combinations, not 1,000 separate features). Shared theme and glass surfaces, physics press depth and startup replay. Inactive main tabs mount only on first visit. Signature defaults and reduced-motion override retained.

Prism stage: original six vector parts now assemble on a lit optical glass disk with a finishing light sweep and brand-only wordmark. Contact lighting follows pointer location on shared glass surfaces; tactile feedback preference is honored by navigation, Kap, time wheels and record feedback. Tool search supports six persistent pinned shortcuts on the dashboard. No patient data is used for personalization.

Prism extends the shared gel indicator into date navigation, adds interactive appearance sample controls, responsive profile header, explicit no-match cabinet state, glass label results, retry and pagination layout, adjustable label reading size, and expand/collapse sections while keeping boxed warnings visible. Animated text shows the current value only, avoiding overlapping previous dose totals.

Prism final rendering pass adds palette-aware GPU highlights, a curved organic gel trail, consistent Android route motion without whole-screen fade, tactile quick actions and persistent simple dashboard. docs/PRISM_1000.md tracks exactly 1,000 scoped design/engineering proposals; docs/PRISM_IMPLEMENTATION.md records the implemented subset separately.

## 1.9.1 alignment repair
Fixed the shared press wrapper dropping tight constraints into a loose Stack, which displaced selector icons to the left on actual hardware. Gel geometry now follows measured track bounds, nav uses fixed aligned icon wells, large text/narrow layouts use wrapped navigation, and the content viewport ends above the dock. Added coordinate assertions at five widths; native visual confirmation remains necessary.

1.9.1 follow-up: scrollable profile controls, no-schedule heatmap, keyboard-safe tool sheet, focused input border, current-content entrance without fade, and a conservative per-ID audit of the 1,000-item proposal register. Automated tests do not substitute for Android visual checks.

Prism responsive follow-up: adaptive daily summary and date controls, month navigation consistent with selected day, local offline-label search/sort, improved reader search and warning typography, accessible time wheel. Added targeted real-motion rapid selection tests alongside the 1,000-style reduced-motion smoke matrix.

## 2.0 Atlas medicine finder
Results-first reference workflow: default product labels, normalized international names, bounded multi-ingredient openFDA queries with exact metadata-set postfiltering, separate RxNorm candidate discovery and RXCUI DailyMed lookup, source attribution and ingredient chips, session-only recent searches, direct local registration portal. Zero matches and service failure remain distinct. Candidate metadata is not a guarantee of exact product identity or local registration. Live device/source integration requires verification.

Atlas second pass: exact entered ingredient overlap across separate entries (including combinations and listed naming aliases); source provenance in reader; explicit known DailyMed reference for the reported ibuprofen/acetaminophen query, independent of search results; literal source-name lookup; label contents index; compact app header, responsive page width and scroll keyboard dismissal. No clinical rule coverage expansion or compatibility clearance.

Atlas search hardening: injectable source adapters for deterministic screen tests, literal printed-name lookup, stale-response cancellation, source-error RxNorm alternative, no duplicate known reference card when found in live results, preserved offline provenance, and clearer reader recovery controls. Tests use fixtures, not live API claims.

Atlas workspace redesign: daily schedule and date controls first, compact empty day, grouped quick tools, structured cabinet cards with direct detail and separate removal actions, upcoming filter, reference lookup from a medicine detail with explicit submit, grouped More settings, compact consistent headings and no overlapping cabinet floating menu. No changes to stored medication schema or native alarm delivery. Selected date persists across resume.

Atlas guided schedule editor: three steps (details, timing, review), persistent draft controllers, required name validation, duplicate time and recurrence validation, original illustration customization in review, explicit final save. No automated dose or treatment decisions. Empty label search now prompts for a term instead of requesting the full index unintentionally.

Exact product lookup accepts hyphenated US NDC or DailyMed SET ID without guessing barcode mappings. Whole-workspace reduced-motion smoke tests navigate every destination at three widths and larger text. Search shortcut picker uses a keyboard-safe scroll view.

Atlas refinement: local, non-identifying search suggestions; explicit submitted query and retrieval state; invalidate stale results when editing; always-accessible saved/offline/registration actions; RxNorm order-normalized query and explicit product discovery; source label document title/version carried into snapshots; reader categories based on known section keys, unknown sections retained; empty source labels rejected. No new clinical claims.

## 2.1 Atlas refinement
Palette-aware light/dark brand header, compact dashboard, original six-part cinematic logo on deep blue with an earlier wordmark reveal, time-of-day schedule groups with log-state filters, cabinet sorting and clear-search control. No changes to reminder timing or storage schema. The schedule grouping is display-only.

Atlas 2.1 stability pass: keep the central add slot fixed during saving/storage errors so all destination positions remain stable; preserve historical date selection across resume while following today on a new day; reset displayed dose filter when selecting a date. Added populated schedule and disabled-navigation geometry tests.
