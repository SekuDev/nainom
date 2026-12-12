# 1.8 device acceptance (not completed by CI)
The development APK is not a clinical release. Use fictional records and documents.

| Area | Acceptance exercise | Status |
|---|---|---|
| Install | Upgrade from 1.7 on owner device; retain sample records | Not run on device |
| Motion | Try rapid tab switching, back navigation, time wheel, reduced motion, 60/90/120 Hz | Not run on device |
| Calendar | Confirm weekly, alternate-day and 2–30-day schedules including month/year rollover | Dart test cases added; hardware pending |
| Alarms | Compare native schedule dates, exact/approximate permission, reboot, timezone changes, cancellation and force-stop limitations | Hardware pending |
| App lock | Enable with secure credential, leave/return, reject cancelled credential, disable with credential | Hardware pending |
| Vault | Import sample PNG/JPEG and PDF, page through, remove copy, test corrupt and oversized files, inspect temp cleanup | Hardware/security review pending |
| Transfer | Export on one Android 8+ device, open on another, reject bad password, restore empty cabinet with reminders off | Hardware/security review pending |
| OCR | Printed labels, decimal points, low light and handwriting; verify all characters against original | Hardware pending |
| Medicine source | Verify SET ID, historical versions, product codes, offline date, tables/figures in original | Live network/device review pending |
| Clinical | Pharmacist review of selected alert rules and complete medication data coverage | Independent review pending |
| Release signing | Owner-controlled key and certificate verification | Owner action required |

Remaining software scope: complete validated clinical interaction dataset, national Philippine index integration, full professionally reviewed Filipino medical translation, complete original 44-effect production parity, full family/health/document backup, variable-dose/taper regimen recording, and independent security verification. Do not count test cases or lines changed as distinct user-facing improvements.
