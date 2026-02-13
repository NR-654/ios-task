## Offline Notes iOS App - Technical Design

### 1. Overview

This document describes the architecture and implementation of an offline-capable iOS Notes application with authentication, notes management, and photo attachments. The app is built with **SwiftUI**, uses **JSON files** for persistence, and stores images in the app's **Documents** directory. Passwords are stored **only in encrypted (hashed) form**.

Target: iOS 13 and above (supports both lower and latest iOS versions reasonably while using modern APIs).

---

### 2. Architecture

- **UI Layer (SwiftUI Views)**: `RootView`, `AuthContainerView`, `LoginView`, `SignupView`, `HomeView`, `NoteDetailView`, `AddNoteView`, `ImagePicker`.
- **ViewModels (MVVM)**:
  - `AuthViewModel` – handles login/signup and current user state.
  - `NotesViewModel` – handles listing, creating, and loading notes for a user.
- **Models**:
  - `User` – represents an authenticated user and their credentials (hashed).
  - `Note` – represents a note with title, description, and image file names.
- **Services**:
  - `PersistentStorage` – JSON and image-based offline storage (users, notes, photos).
  - `Validator` – centralized input validation (mobile, email, password, note fields).
  - `PasswordEncryptor` – SHA-256 hashing using CryptoKit.

---

### 3. Data Model

- **User**
  - `id: UUID`
  - `name: String`
  - `mobile: String`
  - `email: String`
  - `passwordHash: String` (encrypted with SHA-256)

- **Note**
  - `id: UUID`
  - `userId: UUID` (foreign key to `User`)
  - `title: String` (5–100 chars)
  - `description: String` (100–1000 chars)
  - `imageFileNames: [String]` (filenames in Documents directory)
  - `createdAt: Date`
  - `updatedAt: Date`

---

### 4. Persistence Strategy (Offline Support)

- **Users and Notes**
  - Stored as JSON arrays in the app's **Documents** directory:
    - `users.json`
    - `notes.json`
  - Accessed via `PersistentStorage`:
    - `loadUsers()`, `saveUsers(_:)`
    - `loadNotes()`, `saveNotes(_:)`

- **Images**
  - Each image is saved as a JPEG file with a random UUID-based filename.
  - The `Note` model stores the list of file names (`imageFileNames`).
  - Loaded on demand via `loadImage(named:)`.

This design ensures that **all data is stored locally** and available offline.

---

### 5. Validation Rules

Implemented in `Validator`:

- **Mobile (Indian)**:
  - Regex: `^(\+91|0)?[6-9]\d{9}$`
  - Allows:
    - `9876543210`
    - `+919876543210`
    - `09876543210`

- **Email**:
  - Standard regex validation.
  - Local-part (before `@`) length: 4–25.
  - Domain part (before TLD) length: 4–25.

- **Password**:
  - Length: 8–15 characters.
  - First character: **lowercase**.
  - At least **2 uppercase** characters.
  - At least **2 digits**.
  - At least **1 special character** (e.g. `!@#$...`).
  - Must **not contain the user’s name** (case-insensitive, spaces stripped).

- **Note Fields**:
  - Title: 5–100 characters.
  - Description: 100–1000 characters.

---

### 6. Security (Password Encryption)

- Passwords are never stored in plain text.
- On signup:
  - `PasswordEncryptor.hash(password)` is used to compute a **SHA-256** hash.
  - Only the hex-encoded hash is stored in the `User.passwordHash` field.
- On login:
  - The entered password is hashed and compared to the stored hash.

This is a one-way encryption suitable for test/demo apps.

---

### 7. UI & Navigation Flow

- **`NotesAppApp` (@main)**:
  - Root entry point that hosts `RootView`.

- **`RootView`**:
  - Creates and injects `AuthViewModel` and `NotesViewModel`.
  - If `currentUser == nil` → shows `AuthContainerView`.
  - If `currentUser != nil` → shows `HomeView`.

- **`AuthContainerView`**:
  - Two-tab (`Picker`) interface:
    - **Login** tab → `LoginView`
    - **Sign Up** tab → `SignupView`

- **`LoginView`**:
  - Fields: `Mobile/Email`, `Password`.
  - On submit: calls `authViewModel.login(identifier:password:)`.

- **`SignupView`**:
  - Fields: `Name`, `Mobile`, `Email`, `Password`.
  - On submit: validates data, hashes password, creates new `User`.

- **`HomeView`**:
  - Navigation-based list of all notes for the logged-in user:
    - Each row: **Title**, **Description** (2-line preview), **Photo preview** (first image or placeholder).
  - Tapping a row → `NoteDetailView`.
  - Toolbar:
    - `Logout` button.
    - `+` button to open `AddNoteView` sheet.

- **`NoteDetailView`**:
  - Shows:
    - Image carousel (if any images) via `TabView`.
    - Full title.
    - Full description.

- **`AddNoteView`**:
  - Fields:
    - `Title` (TextField).
    - `Description` (TextEditor).
    - Photo section with horizontal scroll of thumbnails.
  - Photo actions:
    - `From Gallery` → opens `ImagePicker` with `.photoLibrary`.
    - `From Camera` → opens `ImagePicker` with `.camera` (if available).
    - Max 10 photos enforced.
  - On save:
    - Validates title/description.
    - Saves images and note via `NotesViewModel`.

- **`ImagePicker`**:
  - UIKit bridge (`UIViewControllerRepresentable`) over `UIImagePickerController`.
  - Supports both camera and gallery image selection.

---

### 8. Functional Diagram (High-level)

```mermaid
flowchart TD
    A[Launch App] --> B{Is user logged in?}
    B -- No --> C[AuthContainerView\n(Login / Signup)]
    C -->|Login Success| D[HomeView\n(Notes List)]
    C -->|Signup Success| D

    D --> E[Tap + Add Note]
    E --> F[AddNoteView]
    F -->|Save with validation| D

    D --> G[Tap Note Row]
    G --> H[NoteDetailView]

    D --> I[Logout]
    I --> C
```

---

### 9. Screen Compatibility

- **Responsive Layout**:
  - SwiftUI stacks (`VStack`, `HStack`, `List`, `NavigationView`) and system text styles ensure dynamic resizing.
  - Uses relative sizing (`frame(maxWidth: .infinity)`) and adaptive list rows.
  - Works across iPhone screen sizes and orientations.

- **iOS Versions**:
  - Designed for iOS 13+ where SwiftUI and CryptoKit are available.
  - For very old iOS versions, a UIKit-based version would be needed; out of scope for this test.

---

### 10. Testing (XCTest)

- `NotesAppTests.swift` contains an `XCTestCase` class with tests for:
  - Indian mobile validation.
  - Email validation.
  - Password validation rules (length, first lowercase, uppercase count, digits, special characters, name exclusion).
  - Consistency of password hashing.

To use in Xcode:

1. Create an iOS App project (SwiftUI, iOS 13+).
2. Add the Swift source files (`Models.swift`, `ValidationAndSecurity.swift`, `StorageService.swift`, `ViewModels.swift`, `ImagePicker.swift`, `Views.swift`, `NotesAppApp.swift`) into the main app target.
3. Add `NotesAppTests.swift` into the test target and replace `YourAppModuleName` with the actual app module name.
4. Run tests via the Test navigator or `Cmd+U`.

---

### 11. How to Integrate in Xcode (Step-by-step)

1. Open Xcode and create a new **iOS App** project (SwiftUI lifecycle).
2. Set minimum iOS to **13.0** or later.
3. In the project navigator, create groups:
   - `Models`, `ViewModels`, `Services`, `Views`, `Supporting Files`, `Tests`.
4. Copy each Swift file from this folder into the appropriate group.
5. Replace the auto-generated `App` and initial `ContentView` with:
   - `NotesAppApp.swift` as the `@main` entry point.
   - `RootView` as the first screen.
6. Add any required usage descriptions to `Info.plist`:
   - `NSCameraUsageDescription`
   - `NSPhotoLibraryUsageDescription`
7. Build and run on a simulator or device. Use the Signup flow to create a user, then log in and create notes.

---

### 12. Summary

- Fully offline app using local JSON and image files.
- Secure password handling with SHA-256 hashing.
- Comprehensive validations for mobile, email, password, and note fields.
- SwiftUI-based, resolution-independent UI that adapts to various screen sizes.
- Includes an XCTest file for validating critical business logic.

