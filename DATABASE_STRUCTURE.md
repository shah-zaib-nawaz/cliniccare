# ClinicCare – Firestore Database Structure

## Collections & Fields

### `users/{uid}`
- `uid` (string)
- `fullName` (string)
- `email` (string)
- `phone` (string)
- `role` (string: `admin` | `doctor` | `receptionist`)
- `isActive` (boolean)
- `createdAt` (timestamp)

### `doctors/{doctorId}`
- `doctorId` (string)
- `userId` (string, references `users/{uid}`)
- `fullName` (string)
- `email` (string)
- `phone` (string)
- `specialization` (string)
- `qualification` (string)
- `experience` (number)
- `consultationFee` (number)
- `availability` (boolean)

### `receptionists/{receptionistId}`
- `receptionistId` (string)
- `userId` (string, references `users/{uid}`)
- `fullName` (string)
- `email` (string)
- `phone` (string)
- `isActive` (boolean)
- `createdAt` (timestamp)

### `patients/{patientId}`
- `patientId` (string)
- `fullName` (string)
- `dateOfBirth` (timestamp)
- `gender` (string)
- `phone` (string)
- `email` (string, nullable)
- `address` (string)
- `bloodGroup` (string, nullable)
- `emergencyContact` (string, nullable)
- `createdAt` (timestamp)

### `doctorSchedules/{scheduleId}`
- `scheduleId` (string, format `{doctorId}-{dayOfWeek}`)
- `doctorId` (string)
- `dayOfWeek` (string)
- `startTime` (string, `HH:mm`)
- `endTime` (string, `HH:mm`)
- `breakStart` (string, `HH:mm`)
- `breakEnd` (string, `HH:mm`)
- `slotDuration` (number, minutes)
- `isAvailable` (boolean)

### `appointments/{appointmentId}`
- `appointmentId` (string)
- `patientId` (string)
- `doctorId` (string)
- `appointmentDate` (timestamp)
- `startTime` (string)
- `endTime` (string)
- `reason` (string)
- `status` (string: `Pending` | `Confirmed` | `Checked In` | `In Progress` | `Completed` | `Cancelled` | `No Show`)
- `consultationFee` (number)
- `createdAt` (timestamp)

### `appointmentSlotLocks/{lockId}`
- Document ID: `lock_{doctorId}_{yyyy-MM-dd}_{startTime}`
- Used inside Firestore `runTransaction` to guarantee atomic double-booking prevention.

### `visits/{visitId}`
- `visitId`, `appointmentId`, `patientId`, `doctorId`, `complaint`, `symptoms`, `diagnosis`, `treatmentNotes`, `followUpDate`, `remarks`, `createdAt`

### `prescriptions/{prescriptionId}`
- `prescriptionId`, `visitId`, `patientId`, `doctorId`, `medicines` (array of `{name, dosage, frequency, duration}`), `instructions`, `createdAt`

### `payments/{paymentId}`
- `paymentId`, `patientId`, `appointmentId`, `doctorId`, `amount`, `discount`, `paymentMethod`, `paymentStatus`, `paymentDate`

### `notifications/{notificationId}`
- `notificationId`, `userId`, `title`, `message`, `isRead`, `createdAt`

### `clinicSettings/default`
- `clinicName`, `address`, `phone`, `email`, `openingHours`, `defaultSlotDuration`

## Security Considerations
- Receptionists cannot read or write `visits` or `prescriptions`.
- Doctors cannot access `payments` or create staff accounts.
- Only active authenticated users can access clinic data, enforced in `firestore.rules`.
