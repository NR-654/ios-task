import Foundation

// MARK: - User Model

struct User: Codable, Identifiable, Equatable {
    let id: UUID
    var name: String
    var mobile: String
    var email: String
    var passwordHash: String

    init(id: UUID = UUID(), name: String, mobile: String, email: String, passwordHash: String) {
        self.id = id
        self.name = name
        self.mobile = mobile
        self.email = email
        self.passwordHash = passwordHash
    }
}

// MARK: - Note Model

struct Note: Codable, Identifiable, Equatable {
    let id: UUID
    var userId: UUID
    var title: String
    var description: String
    var imageFileNames: [String] // File names stored in app Documents
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        userId: UUID,
        title: String,
        description: String,
        imageFileNames: [String] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.title = title
        self.description = description
        self.imageFileNames = imageFileNames
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

