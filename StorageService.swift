import Foundation
import UIKit

// MARK: - Storage Keys

private enum StorageFile: String {
    case users = "users.json"
    case notes = "notes.json"
}

// MARK: - Persistent Storage

final class PersistentStorage {
    static let shared = PersistentStorage()

    private init() {}

    private var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private func url(for file: StorageFile) -> URL {
        documentsDirectory.appendingPathComponent(file.rawValue)
    }

    // MARK: - Users

    func loadUsers() -> [User] {
        let url = url(for: .users)
        guard let data = try? Data(contentsOf: url) else { return [] }
        do {
            return try JSONDecoder().decode([User].self, from: data)
        } catch {
            print("Failed to decode users: \(error)")
            return []
        }
    }

    func saveUsers(_ users: [User]) {
        let url = url(for: .users)
        do {
            let data = try JSONEncoder().encode(users)
            try data.write(to: url, options: .atomic)
        } catch {
            print("Failed to save users: \(error)")
        }
    }

    // MARK: - Notes

    func loadNotes() -> [Note] {
        let url = url(for: .notes)
        guard let data = try? Data(contentsOf: url) else { return [] }
        do {
            return try JSONDecoder().decode([Note].self, from: data)
        } catch {
            print("Failed to decode notes: \(error)")
            return []
        }
    }

    func saveNotes(_ notes: [Note]) {
        let url = url(for: .notes)
        do {
            let data = try JSONEncoder().encode(notes)
            try data.write(to: url, options: .atomic)
        } catch {
            print("Failed to save notes: \(error)")
        }
    }

    // MARK: - Images

    func saveImage(_ image: UIImage) -> String? {
        let fileName = UUID().uuidString + ".jpg"
        let url = documentsDirectory.appendingPathComponent(fileName)
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        do {
            try data.write(to: url, options: .atomic)
            return fileName
        } catch {
            print("Failed to save image: \(error)")
            return nil
        }
    }

    func loadImage(named fileName: String) -> UIImage? {
        let url = documentsDirectory.appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }
}

