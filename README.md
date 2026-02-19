# 🔐 SecureVault

SecureVault is a production-ready, offline-first Flutter password manager that stores your account credentials — passwords, usernames, banking details, and more — locally on your device with **AES-256 encryption** and **biometric authentication**. Built using Clean Architecture and the Provider pattern, it supports Android, Windows, and Linux.

---

## 📋 Table of Contents

- [Features](#-features)
- [Screenshots Flow](#-app-flow--screens)
- [Architecture](#-architecture)
- [Project Structure](#-project-structure)
- [How the App Works](#-how-the-app-works)
  - [1. App Startup & Initialization](#1-app-startup--initialization)
  - [2. Splash Screen](#2-splash-screen)
  - [3. Biometric Lock Screen](#3-biometric-lock-screen)
  - [4. Home Screen](#4-home-screen)
  - [5. Add / Edit Account](#5-add--edit-account)
  - [6. Account Details Screen](#6-account-details-screen)
  - [7. Backup & Restore](#7-backup--restore)
  - [8. Sort & Filter](#8-sort--filter)
- [Encryption System](#-encryption-system)
- [Database Schema](#-database-schema)
- [Dependencies](#-dependencies)
- [Getting Started](#-getting-started)
- [Platform-Specific Notes](#-platform-specific-notes)

---

## ✨ Features

| Feature | Description |
|---|---|
| 🔐 AES-256 Encryption | All passwords and usernames are encrypted before being saved to the database |
| 🤳 Biometric Auth | Fingerprint / Face ID gate before accessing the vault |
| 🗂 Category Filtering | Organize credentials: Social Media, Email, Banking, Work, Shopping, Entertainment, Other |
| 🔍 Live Search | Search accounts by name, username, category, or description |
| 📊 Sort Options | Sort by Date Modified, Name (A–Z), or Category |
| 💾 Backup & Restore | Export all accounts to a `.svbackup` file and restore later |
| 📤 Share Backup | Share the backup file via any installed app (share sheet) |
| 🧩 Custom Fields | Add arbitrary label-value pairs to any account |
| 📋 Clipboard Copy | One-tap copy for username, password, mobile, and URL |
| 🌙 Dark Theme | Deep dark UI with purple gradient accents |
| 🖥 Multi-Platform | Android, Windows, and Linux support |

---

## 🗺 App Flow / Screens

```
App Launch
    │
    ▼
┌─────────────────┐
│   Splash Screen  │  ← 2s animated logo + initialization
└────────┬────────┘
         │
    Biometric Enabled?
    ┌────┴─────┐
   YES        NO
    │          │
    ▼          ▼
┌──────────┐  ┌────────────┐
│ Biometric│  │ Home Screen│
│   Lock   │  │            │
└────┬─────┘  └─────┬──────┘
     │               │
  Authenticated?     │
  ┌──┴───┐           │
 YES     NO          │
  │      │           │
  ▼   [Retry]        │
┌─────────────────────┐
│     Home Screen      │  ← Account list, search, filter, sort
└──────────┬──────────┘
           │
   ┌───────┴────────┐
   │                │
   ▼                ▼
┌────────┐    ┌──────────────┐
│Add/Edit│    │Account Detail│
│Account │    │    Screen    │
└────────┘    └──────────────┘
```

---

## 🏛 Architecture

SecureVault follows **Clean Architecture** divided into three layers:

```
lib/
├── core/               ← Shared utilities, constants, errors
├── data/               ← Data sources, models, repository implementations
├── domain/             ← Entities, abstract repositories, use cases
└── presentation/       ← Screens, widgets, providers (UI layer)
```

**Data Flow:**
```
UI (Screen)
   ↓ calls
Provider (AccountProvider / BiometricProvider)
   ↓ calls
Use Case (AddAccountUseCase, DeleteAccountUseCase, etc.)
   ↓ calls
Repository (AccountRepository interface)
   ↓ implemented by
AccountRepositoryImpl
   ↓ uses
AccountLocalDataSource (SQLite via sqflite)
   ↓ encrypts/decrypts via
EncryptionHelper (AES-256 + FlutterSecureStorage)
```

---

## 📁 Project Structure

```
lib/
├── main.dart                             # Entry point, DI wiring
│
├── core/
│   ├── constants/
│   │   ├── app_colors.dart               # Color palette & gradients
│   │   └── app_constants.dart            # DB name, categories, sort keys
│   ├── errors/
│   │   ├── exceptions.dart               # DatabaseException, EncryptionException, etc.
│   │   └── failures.dart                 # Failure classes for Either error handling
│   └── utils/
│       ├── biometric_helper.dart         # Wraps local_auth
│       ├── encryption_helper.dart        # AES-256 encrypt/decrypt, key management
│       └── file_helper.dart              # Backup file creation, sharing, picking
│
├── data/
│   ├── datasources/local/
│   │   └── account_local_datasource.dart # SQLite CRUD + encrypt/decrypt bridge
│   ├── models/
│   │   └── account_model.dart            # JSON serialization, Entity conversion
│   └── repositories/
│       └── account_repository_impl.dart  # Implements domain repository
│
├── domain/
│   ├── entities/
│   │   └── account_entity.dart           # Pure Dart entity + CustomField
│   ├── repositories/
│   │   └── account_repository.dart       # Abstract interface
│   └── usecases/
│       ├── add_account_usecase.dart
│       ├── update_account_usecase.dart
│       ├── delete_account_usecase.dart
│       ├── get_all_accounts_usecase.dart
│       ├── backup_accounts_usecase.dart
│       └── restore_accounts_usecase.dart
│
└── presentation/
    ├── providers/
    │   ├── account_provider.dart          # Manages account state + filtering/sorting
    │   └── biometric_provider.dart        # Manages biometric availability & auth state
    ├── screens/
    │   ├── splash_screen.dart
    │   ├── biometric_lock_screen.dart
    │   ├── home_screen.dart
    │   ├── add_edit_account_screen.dart
    │   └── account_details_screen.dart
    └── widgets/
        ├── account_card.dart              # List item card
        ├── search_bar_widget.dart         # Search input bar
        ├── sort_filter_bottom_sheet.dart  # Sort & category filter sheet
        └── custom_text_field.dart         # Reusable styled text field
```

---

## 🔍 How the App Works

### 1. App Startup & Initialization

When the app launches in `main.dart`, all dependencies are wired up manually (no third-party DI container):

**Step-by-step:**
1. `FlutterSecureStorage` is created — this is the secure keychain/keystore wrapper.
2. `EncryptionHelper` is initialized:
   - Checks if an AES key and IV already exist in secure storage.
   - If **not**, generates a new 256-bit key and 128-bit IV using `encrypt.Key.fromSecureRandom()`, then stores them in `FlutterSecureStorage`.
   - If they **exist**, loads them from secure storage.
3. `BiometricHelper` is created using `LocalAuthentication`.
4. `FileHelper` is created for backup/restore file operations.
5. All **use cases** are instantiated and injected with the repository.
6. Two `ChangeNotifierProvider`s — `AccountProvider` and `BiometricProvider` — are registered at the root via `MultiProvider`.
7. The app starts at `SplashScreen`.

---

### 2. Splash Screen

**File:** `presentation/screens/splash_screen.dart`

The splash screen runs a 1500ms **fade + scale animation** on the lock icon and app name.

**Simultaneously**, `_initializeApp()` runs:
1. Calls `BiometricProvider.initialize()`:
   - Checks if the device supports biometrics (`canCheckBiometrics` or `isDeviceSupported`).
   - Reads the `biometric_enabled` flag from `FlutterSecureStorage`.
2. Waits 2 seconds total (for animation completion).
3. **Decision:**
   - If biometric is **available AND enabled** → navigate to `BiometricLockScreen`.
   - Otherwise → load accounts from the database and navigate to `HomeScreen`.

---

### 3. Biometric Lock Screen

**File:** `presentation/screens/biometric_lock_screen.dart`

This screen acts as a security gate.

**Step-by-step:**
1. Displayed with a large fingerprint icon and "Authenticate to continue" prompt.
2. `_authenticate()` is called automatically via `addPostFrameCallback` on init.
3. Calls `BiometricProvider.authenticate()` which uses `local_auth`:
   - Shows the Android biometric dialog with a custom title: *"Biometric Authentication"*.
   - The `biometricOnly: false` option allows PIN/pattern as fallback.
4. **On success:**
   - `AccountProvider.loadAccounts()` is called to fetch all accounts from SQLite.
   - Navigates to `HomeScreen` using `pushReplacement`.
5. **On failure:** Shows an error dialog with a retry option.

> **Note:** The "Authenticate with Fingerprint / Face ID" button allows manual re-trigger if auto-auth fails.

---

### 4. Home Screen

**File:** `presentation/screens/home_screen.dart`

The main screen showing all saved accounts.

**Layout:**
- **AppBar:** Title "SecureVault" + Filter icon + Backup icon.
- **Search Bar:** Persistent `SearchBarWidget` at the top.
- **Account List:** `ListView.builder` displaying `AccountCard` widgets.
- **FAB:** "Add Account" floating action button.

**How the list works:**
1. `AccountProvider` holds `_accounts` (full list) and `_filteredAccounts` (displayed list).
2. On any change (search, filter, sort), `_applyFiltersAndSort()` runs:
   - **Search filter:** Matches against `websiteName`, `username`, `category`, `description`.
   - **Category filter:** Hides accounts not matching `_selectedCategory` (unless "All" is selected).
   - **Sort:** Sorts by `updatedAt DESC` (default), `websiteName ASC`, or `category ASC`.
3. The `Consumer<AccountProvider>` widget rebuilds the list on every `notifyListeners()` call.
4. Tapping an account card:
   - If biometric is **enabled**: Triggers biometric auth before navigation.
   - If biometric is **disabled**: Navigates directly to `AccountDetailsScreen`.
5. Pull-to-refresh calls `provider.loadAccounts()` to re-fetch from SQLite.

**Empty states:**
- No accounts yet → "Tap + to add your first account"
- Search with no results → "Try a different search"
- Loading state → `CircularProgressIndicator`
- Error state → Error message + "Retry" button

---

### 5. Add / Edit Account

**File:** `presentation/screens/add_edit_account_screen.dart`

Handles both **creating** a new account and **editing** an existing one (detected by whether `account` is `null`).

**Form Fields:**

| Field | Required | Notes |
|---|---|---|
| Icon | ✅ | Emoji picker (16 options: 🔒 📧 🏦 🛒 🎮 📱 💼 ...) |
| Website Name | ✅ | Validated — cannot be empty |
| Category | ✅ | Dropdown: Social Media, Email, Banking, Work, Shopping, Entertainment, Other |
| Username / Email | ✅ | Validated — cannot be empty |
| Password | ✅ | Toggleable visibility |
| Mobile Number | ❌ | Optional |
| Website URL | ❌ | Optional |
| Description | ❌ | Optional, multi-line |
| Custom Fields | ❌ | Any number of label-value pairs |

**Step-by-step save flow:**
1. `_formKey.currentState!.validate()` runs all validators.
2. An `AccountEntity` is constructed from form values.
3. A loading `CircularProgressIndicator` dialog is shown.
4. If **new** account: `accountProvider.addAccount()` is called.
   - A UUID v4 is generated for the `id`.
   - `createdAt` and `updatedAt` are set to `DateTime.now()`.
5. If **editing**: `accountProvider.updateAccount()` is called.
   - Only `updatedAt` is refreshed.
6. The repository calls `AccountLocalDataSourceImpl.addAccount()` / `updateAccount()`.
7. Before writing to SQLite, `_encryptAccountData()` encrypts:
   - `username` → AES-256 encrypted Base64 string
   - `password` → AES-256 encrypted Base64 string
   - `mobile` (if present) → AES-256 encrypted Base64 string
8. On success → pop screen + show green success SnackBar.
9. On failure → show red error SnackBar with the failure message.

**Custom Fields:**
- Tapping "Add Field" opens a dialog with Label and Value inputs.
- Each custom field appears as a card with a delete button.
- Stored as a JSON-encoded array in the `custom_fields` column.

---

### 6. Account Details Screen

**File:** `presentation/screens/account_details_screen.dart`

Displays all saved information for a selected account in a read-only view.

**Layout:**
- **Header Card:** Shows the emoji icon, website name, and category badge.
- **Detail Cards:** Separate cards for Username, Password, Mobile, URL, Description.
- **Custom Fields Section:** Rendered if any custom fields exist.
- **Metadata:** Created At and Last Updated timestamps.

**Key interactions:**
- **Copy button** on each field → copies value to clipboard via `Clipboard.setData()`, shows a green SnackBar.
- **Password visibility toggle** → switches between `••••••••••••` and plain text.
- **Edit button (pencil icon):**
  - If biometric is enabled → triggers authentication before opening `AddEditAccountScreen`.
  - Otherwise → navigates directly.
- **Delete button (trash icon):**
  - Shows a confirmation `AlertDialog`.
  - On confirm: calls `accountProvider.deleteAccount(id)`.
  - On success: pops the details screen and shows a success SnackBar.

---

### 7. Backup & Restore

**File:** `core/utils/file_helper.dart`, `presentation/screens/home_screen.dart`

Accessed via the **backup icon** in the HomeScreen AppBar.

#### Backup Flow (Export):

1. User taps **"Backup Accounts"** from the bottom sheet.
2. `AccountProvider.backupAccounts()` is called.
3. The use case calls `AccountLocalDataSourceImpl.backupAccounts()`:
   - Fetches all raw (still-encrypted) rows from SQLite.
   - Wraps them in a JSON object:
     ```json
     {
       "version": 1,
       "timestamp": 1708000000000,
       "accounts": [ ... ]
     }
     ```
4. `FileHelper.createBackupFile()` saves the JSON:
   - **Android:** `/storage/emulated/0/SecureVault/secure_vault_backup_{timestamp}.svbackup`
   - **Windows/Linux:** `Documents/SecureVault/secure_vault_backup_{timestamp}.svbackup`
5. A success dialog confirms the save path.

> **Security Note:** The backup file contains the data in its encrypted form (as stored in the DB). The AES key remains in device-specific `FlutterSecureStorage`.

#### Restore Flow (Import):

1. User taps **"Restore Accounts"**.
2. `FileHelper.pickBackupFile()` opens the system file picker.
3. The file extension is validated — only `.svbackup` files are accepted.
4. `FileHelper.validateBackupFile()` checks that the JSON has `version` and `accounts` keys.
5. `AccountLocalDataSourceImpl.restoreAccounts()` runs in a **database transaction**:
   - **Deletes all** existing account rows.
   - Inserts the backup accounts row by row.
6. `AccountProvider.loadAccounts()` is called to refresh the UI.

---

### 8. Sort & Filter

**File:** `presentation/widgets/sort_filter_bottom_sheet.dart`

Opened by tapping the filter icon in the AppBar.

**Sort Options:**
| Option | Key | Behavior |
|---|---|---|
| Date Modified | `date` | `updatedAt DESC` (default) |
| Name | `name` | `websiteName ASC` |
| Category | `category` | `category ASC` |

**Category Filters (with live count):**
- All, Social Media, Email, Banking, Work, Shopping, Entertainment, Other
- Shown as tappable `FilterChip` widgets.
- Each chip displays the count of accounts in that category.
- Selecting a chip calls `accountProvider.filterByCategory(category)`.

**"Clear All" button** resets both sort and filter to defaults.

All filtering and sorting happens **in-memory** on the `_accounts` list — no additional database queries are made.

---

## 🔒 Encryption System

**File:** `core/utils/encryption_helper.dart`

SecureVault uses **AES-256 encryption** (CBC mode).

| Component | Implementation |
|---|---|
| Algorithm | AES-256 |
| Key size | 256 bits (32 bytes) |
| IV size | 128 bits (16 bytes) |
| Key storage | `FlutterSecureStorage` (Android Keystore / iOS Keychain) |
| Output format | Base64-encoded string |
| Password hashing | SHA-256 via `crypto` package |

**Encrypted fields (per account):**
- `username`
- `password`
- `mobile` (if provided)

**Unencrypted fields** (non-sensitive):
- `id`, `icon`, `website_name`, `category`, `description`, `url`, `custom_fields`, `created_at`, `updated_at`

**Key lifecycle:**
1. On first app launch → generate key + IV → store in `FlutterSecureStorage`.
2. On subsequent launches → read key + IV from `FlutterSecureStorage`.
3. Keys are **never stored in the database or backup file**.

> ⚠️ This means a backup restored on a **different device** will fail to decrypt because the AES key is device-specific.

---

## 🗄 Database Schema

**Database file:** `secure_vault.db` (SQLite)

**Table:** `accounts`

| Column | Type | Notes |
|---|---|---|
| `id` | TEXT PRIMARY KEY | UUID v4 |
| `icon` | TEXT NOT NULL | Emoji character |
| `website_name` | TEXT NOT NULL | Plaintext |
| `username` | TEXT NOT NULL | **AES-256 encrypted** |
| `password` | TEXT NOT NULL | **AES-256 encrypted** |
| `category` | TEXT | Nullable |
| `mobile` | TEXT | Nullable, **AES-256 encrypted** |
| `description` | TEXT | Nullable |
| `url` | TEXT | Nullable |
| `custom_fields` | TEXT | Nullable, JSON-encoded array |
| `created_at` | INTEGER NOT NULL | Unix milliseconds |
| `updated_at` | INTEGER NOT NULL | Unix milliseconds |

**Indexes:**
- `idx_website_name` on `website_name`
- `idx_category` on `category`

---

## 📦 Dependencies

```yaml
dependencies:
  provider: ^6.1.2           # State management
  sqflite: ^2.3.3+1          # SQLite for Android/iOS
  sqflite_common_ffi: ^2.3.5 # SQLite for Windows/Linux desktop
  path_provider: ^2.1.3      # App directories (Documents, etc.)
  path: ^1.9.0               # Path joining utilities
  encrypt: ^5.0.3            # AES-256 encryption
  crypto: ^3.0.3             # SHA-256 hashing
  flutter_secure_storage: ^9.2.2  # Secure key storage (Keystore/Keychain)
  local_auth: ^2.2.0         # Biometric authentication
  local_auth_android: ^1.0.43     # Android-specific biometric messages
  uuid: ^4.4.0               # UUID v4 generation
  file_picker: ^8.0.6        # File picker for backup restore
  share_plus: ^12.0.1        # Share backup file via share sheet
  permission_handler: ^12.0.1     # External storage permissions (Android)
  dartz: ^0.10.1             # Functional Either<Failure, Success> type
  intl: ^0.19.0              # Date formatting
  google_fonts: ^6.2.1       # Custom fonts
  cupertino_icons: ^1.0.8    # iOS-style icons
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `^3.8.1`
- Dart SDK `^3.8.1`
- Android Studio or VS Code with Flutter plugin
- For Android: Min SDK 21+
- For Windows: Visual Studio Build Tools

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/your-username/secure_vault.git
cd secure_vault

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run
```

### Android Setup

Add the following permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<!-- Biometric Authentication -->
<uses-permission android:name="android.permission.USE_BIOMETRIC"/>
<uses-permission android:name="android.permission.USE_FINGERPRINT"/>

<!-- External Storage for Backup -->
<uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
```

Add `FlutterFragmentActivity` as the activity base class for biometric support:

```xml
<activity
    android:name=".MainActivity"
    android:launchMode="singleTop"
    ...>
```

Ensure `MainActivity.kt` extends `FlutterFragmentActivity`:

```kotlin
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity: FlutterFragmentActivity()
```

### Windows Setup

No additional setup required. `sqflite_common_ffi` handles SQLite on desktop automatically.

---

## 🖥 Platform-Specific Notes

| Feature | Android | Windows | Linux |
|---|---|---|---|
| SQLite | `sqflite` | `sqflite_common_ffi` | `sqflite_common_ffi` |
| Biometric | ✅ Fingerprint / Face | ❌ Not supported | ❌ Not supported |
| Backup path | `/storage/emulated/0/SecureVault/` | `Documents/SecureVault/` | `Documents/SecureVault/` |
| Share backup | ✅ Via share sheet | ❌ (File saved locally) | ❌ (File saved locally) |
| Secure storage | Android Keystore | Windows DPAPI | Secret Service |

---

## 🛡 Security Considerations

1. **AES key is device-bound** — stored in `FlutterSecureStorage` which uses the platform's native secure enclave (Android Keystore). The key never appears in the backup file.
2. **Backup files contain encrypted data** — even if the `.svbackup` file is intercepted, the passwords remain AES-256 encrypted.
3. **Biometric gate is optional** — users can disable biometric lock in settings, but it is recommended to keep it enabled.
4. **No network calls** — this app is entirely offline-first. No data ever leaves the device.
5. **In-memory decryption only** — data is decrypted only when read from the database and displayed, never stored in decrypted form on disk.

---

## 📄 License

This project is for personal and educational use.

---

*Built with ❤️ using Flutter and Clean Architecture.*
