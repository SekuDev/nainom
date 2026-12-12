# Nainom roadmap
## Continuum 0.2.0
- Flutter UI, schedule and logging, Azure theme, large text/reduced motion, local preferences.
- MotionCore demo lab: press scale, color/corner morph, number pop, icon and text swaps, saved state, checkbox, card tilt approximation, expandable panel, rotation, snackbar. Not all 44 effects.
- KnowledgeCore: on-demand DailyMed SPL label lookup (US), official links, failure/empty handling.
- TimeCore: native permission diagnostics and immediate test notification only.
- InsightCore: seven-day record overview derived from current schedules, not historical adherence.
- GuideCore: built-in expandable tutorial.
- PrivacyCore: Android backup disabled; storage remains unencrypted.
- SafetyCore: exact text match only; unknown interactions never classified as safe.
## Remaining release gates
- Native recurring alarm implementation, permissions, time-zone/boot/force-stop and device tests; do not rely on current test notification.
- Structured encrypted storage, reliable transactional writes, migration and data export/deletion.
- Proper medication identity (strength/form/route/brand), Philippine coverage, verified label selection and clinically validated interaction dataset with appropriate licensing, provenance and independent professional review.
- Multiple times within a medicine profile, historical schedule versions, caregiver profiles and explicit consent, inventory, scanning and emergency information.
- Complete 44-effect MotionCore catalog, final logo assets, performance profiling, localization and accessibility testing.
- Regulatory/privacy review and production signing before public release. No real patient data until security and clinical readiness are independently verified.
