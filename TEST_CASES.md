# ClinicCare – Test Cases

| ID | Module | Scenario | Expected Result | Status |
|---|---|---|---|---|
| TC-01 | Auth | Valid login with Admin/Doctor/Receptionist | Navigates to role-specific dashboard | Implemented |
| TC-02 | Auth | Invalid email or short password | Displays validation / auth error | Implemented |
| TC-03 | Auth | Logout from Profile | Clears session and returns to Login | Implemented |
| TC-04 | Routing | Doctor attempts to access Admin route | Redirected to Doctor dashboard | Implemented |
| TC-05 | Patient | Register new patient with valid fields | Saves patient with auto-generated ID | Implemented |
| TC-06 | Patient | Search patient by name, phone, or ID | Filters matching patient records | Implemented |
| TC-07 | Patient | Delete patient with active appointment | Blocked with clear error message | Implemented |
| TC-08 | Appointment | Book available slot within working hours | Saved atomically via transaction | Implemented |
| TC-09 | Appointment | Double-book same doctor/date/time slot | Rejected by conflict check / lock | Implemented |
| TC-10 | Appointment | Cancel appointment | Status becomes Cancelled; slot released | Implemented |
| TC-11 | Clinical | Doctor records visit and creates Rx | Visit & Rx saved; appointment Completed | Implemented |
| TC-12 | Clinical | Generate and share Prescription PDF | Renders clinic, patient, meds, signature | Implemented |
| TC-13 | Payments | Record payment with discount | Calculates net total; generates PDF receipt | Implemented |
| TC-14 | Security | Receptionist reads `visits`/`prescriptions` | Denied by `firestore.rules` | Enforced in rules |
| TC-15 | Security | Doctor reads `payments` | Denied by `firestore.rules` | Enforced in rules |

> **Note:** Unit tests in `test/clinic_care_test.dart` cover slot generation, input validators, and payment total calculation. Run `flutter test` after installing Flutter SDK.
