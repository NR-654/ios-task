import Foundation
import UIKit

// MARK: - Auth ViewModel

final class AuthViewModel: ObservableObject {
    @Published var currentUser: User?
    @Published var errorMessage: String?

    private var users: [User] = []
    private let storage = PersistentStorage.shared

    init() {
        self.users = storage.loadUsers()
    }

    func login(identifier: String, password: String) {
        errorMessage = nil
        let hash = PasswordEncryptor.hash(password)
        let trimmed = identifier.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        if let user = users.first(where: {
            $0.email.lowercased() == trimmed || $0.mobile == trimmed
        }), user.passwordHash == hash {
            currentUser = user
        } else {
            errorMessage = "Invalid credentials."
        }
    }

    func signup(name: String, mobile: String, email: String, password: String) {
        errorMessage = nil

        do {
            if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                throw ValidationError.emptyField("Name")
            }
            try Validator.validateIndianMobile(mobile)
            try Validator.validateEmail(email)
            try Validator.validatePassword(password, userName: name)
        } catch {
            errorMessage = error.localizedDescription
            return
        }

        let normalizedEmail = email.lowercased()

        if users.contains(where: { $0.email.lowercased() == normalizedEmail || $0.mobile == mobile }) {
            errorMessage = "User with this email or mobile already exists."
            return
        }

        let hash = PasswordEncryptor.hash(password)
        let user = User(name: name, mobile: mobile, email: normalizedEmail, passwordHash: hash)
        users.append(user)
        storage.saveUsers(users)
        currentUser = user
    }

    func logout() {
        currentUser = nil
    }
}

// MARK: - Notes ViewModel

final class NotesViewModel: ObservableObject {
    @Published private(set) var notes: [Note] = []
    @Published var errorMessage: String?

    private let storage = PersistentStorage.shared
    private var allNotes: [Note] = []

    init() {
        allNotes = storage.loadNotes()
    }

    func loadNotes(for userId: UUID) {
        notes = allNotes.filter { $0.userId == userId }
    }

    func addNote(for userId: UUID, title: String, description: String, images: [UIImage]) {
        errorMessage = nil

        do {
            try Validator.validateNoteTitle(title)
            try Validator.validateNoteDescription(description)
        } catch {
            errorMessage = error.localizedDescription
            return
        }

        var imageFileNames: [String] = []
        for img in images.prefix(10) {
            if let fileName = storage.saveImage(img) {
                imageFileNames.append(fileName)
            }
        }

        let now = Date()
        let note = Note(
            userId: userId,
            title: title,
            description: description,
            imageFileNames: imageFileNames,
            createdAt: now,
            updatedAt: now
        )
        allNotes.append(note)
        storage.saveNotes(allNotes)
        loadNotes(for: userId)
    }

    func noteImages(_ note: Note) -> [UIImage] {
        note.imageFileNames.compactMap { storage.loadImage(named: $0) }
    }
}

