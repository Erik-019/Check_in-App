# Product Requirement Document (PRD)
## Smart Class Check-in & Learning Reflection App

**Document Date:** March 13, 2026  
**Status:** Draft  
**Version:** 1.0

---

## 1. Problem Statement

University students need a reliable system to:
- **Confirm physical presence** in classrooms through GPS location and QR code verification
- **Verify participation** in class sessions
- **Reflect on learning experiences** before and after class

Currently, manual attendance tracking is inefficient, unreliable, and lacks learning insights. This app will streamline attendance while capturing valuable student reflection data to improve teaching and learning outcomes.

---

## 2. Target Users

**Primary Users:**
- University students attending classes
- Target Age: 18–25
- Tech Proficiency: High (familiar with mobile apps)

**Secondary Users:**
- Instructors (to review attendance and feedback)
- University administrators (to analyze attendance patterns)

---

## 3. Feature List

### 3.1 Class Check-in (Before Class)
- **Check-in Button:** Students tap to initiate check-in process
- **GPS Location Capture:** System records student's real-time GPS coordinates
- **Timestamp Recording:** Automatic timestamp of check-in actions
- **QR Code Scanning:** Student scans classroom QR code (proof of location)
- **Pre-class Reflection Form:**
  - Topic covered in previous class (text input)
  - Expected topic for today's class (text input)
  - Pre-class mood rating (1–5 scale with emoji indicators)

### 3.2 Class Completion (After Class)
- **Finish Class Button:** Students tap to end class session
- **QR Code Verification:** Student scans QR code again
- **GPS Location Capture:** Record final location
- **Post-class Reflection Form:**
  - What they learned today (short text)
  - Feedback about class/instructor (text input)

### 3.3 Data Persistence
- Store all check-in/check-out records locally (SQLite/localStorage)
- Sync to Firebase for backup and analysis

### 3.4 Authentication (Optional MVP)
- Simple user registration/login
- Student ID-based identification

---

## 4. User Flow

```
┌─────────────────────────────────────────────────────┐
│             STUDENT MORNING ROUTINE                 │
├─────────────────────────────────────────────────────┤
│                                                     │
│  1. Open App → Home Screen                          │
│  2. Tap "Check-in" Button                           │
│  3. GPS Location → Auto-captured                    │
│  4. Scan QR Code → Classroom Verified              │
│  5. Fill Pre-class Form:                            │
│     ├─ Previous topic                               │
│     ├─ Expected topic                               │
│     └─ Pre-class mood (1-5 emoji scale)             │
│  6. Submit → Check-in Complete                      │
│                                                     │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│             CLASS END / CHECKOUT ROUTINE             │
├─────────────────────────────────────────────────────┤
│                                                     │
│  1. Tap "Finish Class" Button                       │
│  2. Scan QR Code Again → Verification              │
│  3. GPS Location → Auto-captured                    │
│  4. Fill Post-class Form:                           │
│     ├─ What they learned                            │
│     └─ Class/Instructor feedback                    │
│  5. Submit → Check-out Complete                     │
│                                                     │
└─────────────────────────────────────────────────────┘
```

---

## 5. Data Fields

### 5.1 Check-in Record
| Field | Type | Required | Notes |
|-------|------|----------|-------|
| Check-in ID | UUID | Yes | Unique identifier |
| Student ID | String | Yes | User identifier |
| Check-in Timestamp | DateTime | Yes | Auto-captured |
| GPS Latitude | Double | Yes | Location coordinates |
| GPS Longitude | Double | Yes | Location coordinates |
| QR Code Data | String | Yes | Scanned QR content |
| Previous Topic | String | Yes | User input |
| Expected Topic | String | Yes | User input |
| Pre-class Mood | Integer (1-5) | Yes | Emoji rating |

### 5.2 Check-out Record
| Field | Type | Required | Notes |
|-------|------|----------|-------|
| Check-out ID | UUID | Yes | Unique identifier |
| Check-in ID | UUID | Yes | FK to check-in |
| Check-out Timestamp | DateTime | Yes | Auto-captured |
| GPS Latitude | Double | Yes | Location coordinates |
| GPS Longitude | Double | Yes | Location coordinates |
| QR Code Data | String | Yes | Scanned QR content |
| Learned Topics | String | Yes | User input |
| Class Feedback | String | Yes | User input |

---

## 6. Minimum Viable Product (MVP) Screens

1. **Home Screen**
   - Welcome message
   - Check-in button
   - View past sessions

2. **Check-in Screen**
   - GPS location display
   - QR code scanner
   - Pre-class reflection form

3. **Finish Class Screen**
   - QR code scanner
   - Post-class reflection form
   - Submit button

4. **Session History Screen** (Optional)
   - List of past check-ins
   - Details view for each session

---

## 7. Technical Stack

| Component | Technology | Reason |
|-----------|-----------|--------|
| **Frontend** | Flutter (Dart) | Cross-platform mobile (iOS/Android) |
| **PDF/Web** | Flutter Web | Easy deployment and demo |
| **Local Storage** | SQLite | Reliable offline data storage |
| **Cloud Backend** | Firebase Realtime DB | Real-time sync and backup |
| **Authentication** | Firebase Auth | Quick setup and integration |
| **GPS Library** | `geolocator` (pub.dev) | Reliable GPS capture |
| **QR Scanner** | `qr_code_scanner` (pub.dev) | Easy QR scanning |
| **Deployment** | Firebase Hosting | Free tier for MVP |

---

## 8. Success Criteria

- ✅ Students can complete check-in in < 2 minutes
- ✅ GPS accuracy within 100 meters of classroom
- ✅ QR code scans reliably
- ✅ All data persists and syncs to Firebase
- ✅ App is deployed and accessible via URL
- ✅ Code is readable and well-documented

---

## 9. Out of Scope (Phase 2+)

- Instructor dashboard
- Advanced analytics
- Multi-language support
- Integration with university student management system
- Attendance reporting APIs

---

## 10. Timeline

| Phase | Task | Duration |
|-------|------|----------|
| 1 | Requirement analysis & design | 30 min |
| 2 | Flutter development (UI + logic) | 90 min |
| 3 | Firebase integration | 30 min |
| 4 | Deployment & README | 30 min |
| **Total** | | **180 min (3 hours)** |

---

**Document End**
