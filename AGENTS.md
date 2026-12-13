# Nainom engineering and design contract

**Web branch override:** For any web application change, read `web/MASTER_PLAN.md` first. Its web-native stack, Cloudflare Pages/Supabase plan, creative design standard, privacy rules and web release gates supersede Android-specific implementation instructions below. The Android project and historical guidance remain preserved on main. No clinical launch or real health data without independent review.

Read this before changing the application. This is our project standard, not a transcription of another developer's private workflow.

## Product and interaction design
- Make the first screen useful immediately. A distinctive interaction should help a real task rather than merely decorate it.
- Use our original blue, capsule character Kap, typography and illustration language. Do not copy another product's brand, assets or private code.
- MotionCore is on by default. Use real springs for interactive surfaces, tactile feedback for intentional navigation, finite GPU effects, state-preserving transitions and locally rendered vector art.
- FluidCore effects are a material language: layered light, deformation, shadows, and restrained blur. Avoid full-screen expensive filters, motion over text entry and obscured warnings.
- Keep the existing reduced-motion preference and Android accessibility settings. Never require animation, color or audio to understand state.
- Every effect should have a named live workflow, fallback, and regression test. A demo is not production integration.

## Engineering
- Keep Flutter for shared interface, native Kotlin for capabilities such as Android alarms and OCR. Select technology for the problem rather than prestige.
- Keep the initial project zero-budget; no new paid services without explicit approval.
- Preserve record compatibility and prior working build links. Validate user input, source identity, privacy, and offline/error states.
- Medication reminders and clinical safety are not entertainment. No streak pressure, rewards, dose suggestions, or mascot-based medical judgment. Never invent label content or turn an unmatched interaction into clearance.
- Use sample data for testing. No real patient records in screenshots or demos.
- Before calling a build ready: static analysis, tests, release APK and artifact verification. Before public clinical release: real-device accessibility and performance tests, reminder/OCR reliability, independent clinical/security review and owner signing.
- For future apps, adapt the principles to that app's purpose, not Nainom's medical-specific interface.

## Public design references
- Adrian Abelarde's product case studies: https://adrianabelarde.com/work/clucky ; https://adrianabelarde.com/work/keeby ; https://adrianabelarde.com/work/anim8 ; https://adrianabelarde.com/work/bendy ; https://adrianabelarde.com/work/ink-ai
- Independent award report: https://www.revenuecat.com/blog/company/shipaton-2026-winners
- Lessons inferred from public work: character integrated with controls, low-latency feedback, reusable vector motion, physical input driving visuals, custom rendering, and shipping a coherent product. These are our derived practices, not claims about his private development process.

For Android-native additions, follow docs/DEVICE_ACCEPTANCE.md. Never represent a passing Flutter test as confirmation of native alarm delivery, document encryption, cross-device transfer, lock behavior or clinical validity. Report exact verified artifact and unresolved device tests.

Prism appearance configurations are not a count of independent features. Use docs/PRISM_1000.md as a candidate/acceptance register, not as release evidence; use docs/PRISM_IMPLEMENTATION.md and CI/device results for shipped claims.
