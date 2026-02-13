import Foundation
import CryptoKit

// MARK: - Validation Errors

enum ValidationError: LocalizedError {
    case invalidMobile
    case invalidEmail
    case invalidPassword(String)
    case emptyField(String)

    var errorDescription: String? {
        switch self {
        case .invalidMobile:
            return "Please enter a valid Indian mobile number."
        case .invalidEmail:
            return "Please enter a valid email address."
        case .invalidPassword(let reason):
            return "Invalid password: \(reason)"
        case .emptyField(let field):
            return "\(field) cannot be empty."
        }
    }
}

// MARK: - Validator

struct Validator {

    // Indian mobile validation: 10 digits, starting with 6-9, optional +91 or 0 prefix
    static func validateIndianMobile(_ mobile: String) throws {
        let trimmed = mobile.trimmingCharacters(in: .whitespacesAndNewlines)
        let pattern = #"^(\+91|0)?[6-9]\d{9}$"#
        let regex = try! NSRegularExpression(pattern: pattern)
        let range = NSRange(location: 0, length: trimmed.utf16.count)
        if regex.firstMatch(in: trimmed, options: [], range: range) == nil {
            throw ValidationError.invalidMobile
        }
    }

    // Email validation:
    // - Basic regex
    // - Local part and domain each between 4 and 25 characters
    static func validateEmail(_ email: String) throws {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)

        let components = trimmed.split(separator: "@")
        guard components.count == 2 else {
            throw ValidationError.invalidEmail
        }
        let localPart = components[0]
        let domainPart = components[1]

        guard (4...25).contains(localPart.count),
              (4...25).contains(domainPart.split(separator: ".").first?.count ?? 0) else {
            throw ValidationError.invalidEmail
        }

        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        let regex = try! NSRegularExpression(pattern: pattern)
        let range = NSRange(location: 0, length: trimmed.utf16.count)
        if regex.firstMatch(in: trimmed, options: [], range: range) == nil {
            throw ValidationError.invalidEmail
        }
    }

    // Password validation:
    // - 8–15 characters
    // - first character lowercase
    // - at least 2 uppercase
    // - at least 2 digits
    // - at least 1 special character
    // - must not contain the user's name (case-insensitive)
    static func validatePassword(_ password: String, userName: String) throws {
        let trimmed = password.trimmingCharacters(in: .whitespacesAndNewlines)

        guard (8...15).contains(trimmed.count) else {
            throw ValidationError.invalidPassword("length must be between 8 and 15 characters.")
        }

        guard let first = trimmed.first, first.isLowercase else {
            throw ValidationError.invalidPassword("first character must be lowercase.")
        }

        let uppercaseCount = trimmed.filter { $0.isUppercase }.count
        guard uppercaseCount >= 2 else {
            throw ValidationError.invalidPassword("must contain at least 2 uppercase letters.")
        }

        let digitsCount = trimmed.filter { $0.isNumber }.count
        guard digitsCount >= 2 else {
            throw ValidationError.invalidPassword("must contain at least 2 digits.")
        }

        let specials = CharacterSet(charactersIn: "!@#$%^&*()-_=+[]{}|;:'\",.<>?/`~\\")
        let specialCount = trimmed.unicodeScalars.filter { specials.contains($0) }.count
        guard specialCount >= 1 else {
            throw ValidationError.invalidPassword("must contain at least 1 special character.")
        }

        if !userName.isEmpty {
            if trimmed.lowercased().contains(userName.lowercased().replacingOccurrences(of: " ", with: "")) {
                throw ValidationError.invalidPassword("must not contain your name.")
            }
        }
    }

    static func validateNoteTitle(_ title: String) throws {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (5...100).contains(trimmed.count) else {
            throw ValidationError.emptyField("Title must be between 5 and 100 characters.")
        }
    }

    static func validateNoteDescription(_ description: String) throws {
        let trimmed = description.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (100...1000).contains(trimmed.count) else {
            throw ValidationError.emptyField("Description must be between 100 and 1000 characters.")
        }
    }
}

// MARK: - Password Hashing

struct PasswordEncryptor {
    static func hash(_ password: String) -> String {
        let data = Data(password.utf8)
        let digest = SHA256.hash(data: data)
        return digest.compactMap { String(format: "%02x", $0) }.joined()
    }
}

