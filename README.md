# Expense Manager - Flutter Technical Challenge

A hybrid Local/Cloud Expense Manager application built with Flutter, implementing relational persistence, reactive state management with BLoC, and robust data synchronization between SQLite and a production API.

## Features

### ✅ Phase 1: Authentication & Onboarding
- **3-screen onboarding walkthrough** with static images
- **Phone Number + OTP Authentication**
  - Step 1: Enter phone number → API returns OTP and user status
  - Step 2: Verify OTP (displayed on-screen for testing)
  - Step 3: 
    - Existing users: Auto-login with token
    - New users: Enter nickname → Create account

### ✅ Phase 2: Relational Schema & Identity
- **UUID-based identity** for all entities (generated locally)
- **Relational Database Schema:**
  - Categories Table: id (UUID), name, is_synced, is_deleted
  - Transactions Table: id (UUID), amount, note, type, category_id (FK), timestamp, is_synced, is_deleted
- **SQL JOIN queries** to fetch category names with transactions

### ✅ Phase 3: Dashboard & UX
- **Home Screen:**
  - Live Total Expense and Total Income
  - 10 most recent transactions (with category names via SQL JOIN)
  - Quick add transaction button
- **Transactions Page:** Full list of all transactions
- **Category Management:** Create and delete expense categories
- **Shimmer loaders** for initial data loads
- **Sync animations** during sync operations

### ✅ Phase 4: Notifications & Limit Tracking
- **Budget Limit Alerts:**
  - Tracks monthly debit (expense) total
  - Triggers local notification when budget limit (₹1000) is exceeded
  - Instant notification on transaction addition that pushes over limit

### ✅ Synchronization Logic
- **Local Actions (Instant UI):**
  - Add: Insert with `is_synced = 0`, update UI immediately
  - Delete: Soft delete with `is_deleted = 1`, filter from UI instantly
- **Sync Workflow (Triggered by Sync Button):**
  1. **Step A: Clean up Deletions**
     - Find all records with `is_deleted = 1`
     - Send to API delete endpoints
     - Permanently delete from local DB after API confirmation
  2. **Step B: Upload New Data**
     - Sync Categories first (batch upload)
     - Sync Transactions second (batch upload)
     - Mark as `is_synced = 1` after API confirmation

## Technical Stack

- **State Management:** `flutter_bloc` + `equatable`
- **Local Database:** `sqflite` (Relational schema)
- **Identity:** `uuid` package (local UUID generation)
- **Notifications:** `flutter_local_notifications`
- **Storage:** `shared_preferences`
- **HTTP Client:** `http`
- **UI Enhancements:** `shimmer`, `intl`

## Project Structure

```
lib/
├── core/
│   ├── api/              # API service layer
│   ├── constants/        # App & API constants
│   ├── database/         # SQLite database helper
│   └── utils/            # Notification service, budget checker
├── data/
│   ├── datasources/      # Local data sources (SQLite)
│   ├── models/           # Data models (Category, Transaction)
│   └── repositories/     # Repository pattern implementation
├── bloc/
│   ├── auth/             # Authentication BLoC
│   ├── category/         # Category management BLoC
│   ├── transaction/      # Transaction management BLoC
│   ├── sync/             # Sync operation BLoC
│   └── onboarding/       # Onboarding flow BLoC
└── presentation/
    ├── screens/          # UI screens
    └── widgets/          # Reusable widgets
```

## Setup Instructions

1. **Install Dependencies:**
   ```bash
   flutter pub get
   ```

2. **Add Onboarding Images:**
   - Place onboarding images in `assets/onboarding/`:
     - `onboarding1.png`
     - `onboarding2.png`
     - `onboarding3.png`
   - Or update the image paths in `onboarding_screen.dart`

3. **Run the App:**
   ```bash
   flutter run
   ```

## API Configuration

The app is configured to use:
- **Base URL:** `https://appskilltest.zybotech.in`

All API endpoints are defined in `lib/core/constants/api_constants.dart`.

## Database Schema

### Categories Table
```sql
CREATE TABLE categories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  is_synced INTEGER NOT NULL DEFAULT 0,
  is_deleted INTEGER NOT NULL DEFAULT 0
)
```

### Transactions Table
```sql
CREATE TABLE transactions (
  id TEXT PRIMARY KEY,
  amount REAL NOT NULL,
  note TEXT,
  type TEXT NOT NULL,
  category_id TEXT NOT NULL,
  timestamp TEXT NOT NULL,
  is_synced INTEGER NOT NULL DEFAULT 0,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (category_id) REFERENCES categories(id)
)
```

## Key Features Implementation

### SQL JOIN for Category Names
Transactions are fetched with category names using SQL JOIN:
```sql
SELECT 
  t.*,
  c.name as category_name
FROM transactions t
LEFT JOIN categories c ON t.category_id = c.id
WHERE t.is_deleted = 0
```

### Budget Limit Checking
- Monitors monthly debit transactions
- Default limit: ₹1000
- Triggers local notification when exceeded
- Checked automatically after each transaction addition

### Sync Flow
1. **Delete Phase:** Removes deleted items from cloud
2. **Upload Phase:** Uploads new categories, then transactions
3. **State Updates:** UI updates reactively via BLoC

## Testing

### Authentication Flow
1. Enter phone number (e.g., `+919876543210`)
2. OTP will be displayed on screen (for testing)
3. Enter OTP to verify
4. If new user, enter nickname
5. App navigates to home screen

### Adding Transactions
1. Click "Add Transaction" button
2. Enter amount, note, select type (credit/debit), and category
3. Transaction appears immediately in UI
4. Budget check runs automatically

### Syncing Data
1. Click sync button in app bar
2. Watch sync progress messages
3. Data syncs: deletions first, then new items

## Notes

- **OTP Display:** OTP is displayed on-screen for testing purposes
- **UUID Generation:** All IDs are generated locally using `uuid` package
- **Offline-First:** App works offline; sync when online
- **Soft Deletes:** Items are soft-deleted locally, permanently removed after sync

## Evaluation Criteria Coverage

✅ **UI Fidelity & UX:** Shimmer loaders, sync animations, form validation  
✅ **BLoC Architecture:** Reactive state management, immutable states, proper DI  
✅ **Core Logic:** Soft delete, relational sync, batch operations  
✅ **Backend Integration:** SQL JOINs, UUID management, local notifications  

## License

This project is part of a technical challenge for a job interview.
