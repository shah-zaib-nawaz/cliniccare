/**
 * Development-only Firebase Admin SDK seed script for ClinicCare.
 * Run locally with a serviceAccountKey.json (NEVER bundle serviceAccountKey.json in the Flutter app).
 *
 * Usage:
 *   npm install firebase-admin
 *   node scripts/seed_demo.js
 */
const { initializeApp, cert } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore, FieldValue, Timestamp } = require('firebase-admin/firestore');
const serviceAccount = require('./serviceAccountKey.json');

initializeApp({
  credential: cert(serviceAccount),
});

const auth = getAuth();
const db = getFirestore();

async function ensureUser(email, password, fullName, phone, role) {
  let userRecord;
  try {
    userRecord = await auth.getUserByEmail(email);
  } catch (_) {
    userRecord = await auth.createUser({
      email,
      password,
      displayName: fullName,
    });
  }
  await db.collection('users').doc(userRecord.uid).set({
    uid: userRecord.uid,
    fullName,
    email,
    phone,
    role,
    isActive: true,
    createdAt: FieldValue.serverTimestamp(),
  });
  return userRecord.uid;
}

async function main() {
  const defaultPass = process.env.DEMO_STAFF_PASSWORD || 'ClinicCare#2026';

  const adminUid = await ensureUser(
    'admin@cliniccare.local',
    defaultPass,
    'Dr. Sarah Jenkins (Admin)',
    '+1 555-0100',
    'admin'
  );
  const doc1Uid = await ensureUser(
    'doctor1@cliniccare.local',
    defaultPass,
    'Dr. Ahmed Hassan',
    '+1 555-0101',
    'doctor'
  );
  const doc2Uid = await ensureUser(
    'doctor2@cliniccare.local',
    defaultPass,
    'Dr. Emily Carter',
    '+1 555-0102',
    'doctor'
  );
  const recUid = await ensureUser(
    'reception@cliniccare.local',
    defaultPass,
    'Maria Lopez',
    '+1 555-0103',
    'receptionist'
  );

  await db.collection('doctors').doc('DOC-1001').set({
    doctorId: 'DOC-1001',
    userId: doc1Uid,
    fullName: 'Dr. Ahmed Hassan',
    email: 'doctor1@cliniccare.local',
    phone: '+1 555-0101',
    specialization: 'Cardiologist',
    qualification: 'MBBS, MD (Cardiology)',
    experience: 11,
    consultationFee: 120,
    availability: true,
  });

  await db.collection('doctors').doc('DOC-1002').set({
    doctorId: 'DOC-1002',
    userId: doc2Uid,
    fullName: 'Dr. Emily Carter',
    email: 'doctor2@cliniccare.local',
    phone: '+1 555-0102',
    specialization: 'General Physician',
    qualification: 'MBBS, FCPS',
    experience: 7,
    consultationFee: 80,
    availability: true,
  });

  await db.collection('receptionists').doc('REC-1001').set({
    receptionistId: 'REC-1001',
    userId: recUid,
    fullName: 'Maria Lopez',
    email: 'reception@cliniccare.local',
    phone: '+1 555-0103',
    isActive: true,
    createdAt: FieldValue.serverTimestamp(),
  });

  const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  for (const docId of ['DOC-1001', 'DOC-1002']) {
    for (const day of days) {
      await db.collection('doctorSchedules').doc(`${docId}-${day}`).set({
        scheduleId: `${docId}-${day}`,
        doctorId: docId,
        dayOfWeek: day,
        startTime: '09:00',
        endTime: '17:00',
        breakStart: '13:00',
        breakEnd: '14:00',
        slotDuration: 30,
        isAvailable: day !== 'Sunday',
      });
    }
  }

  for (let i = 1; i <= 10; i++) {
    const pid = `PAT-${1000 + i}`;
    await db.collection('patients').doc(pid).set({
      patientId: pid,
      fullName: `Sample Patient ${i}`,
      dateOfBirth: Timestamp.fromDate(new Date(1985 + i, 2, 10 + i)),
      gender: i % 2 === 0 ? 'Female' : 'Male',
      phone: `+1 555-10${String(i).padStart(2, '0')}`,
      email: `patient${i}@example.com`,
      address: `${100 + i} Oak Street`,
      bloodGroup: i % 2 === 0 ? 'A+' : 'O+',
      emergencyContact: '+1 555-9999',
      createdAt: FieldValue.serverTimestamp(),
    });
  }

  console.log('Seeded ClinicCare demo data. Admin UID:', adminUid);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
