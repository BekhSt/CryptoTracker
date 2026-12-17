import Foundation
import Combine
import UIKit

@MainActor
final class ProfileViewModel: ObservableObject {

    @Published var name: String {
        didSet {
            UserDefaults.standard.set(name, forKey: "profileName")
        }
    }

    @Published var email: String {
        didSet {
            UserDefaults.standard.set(email, forKey: "profileEmail")
        }
    }

    @Published private(set) var avatarData: Data?

    private var avatarURL: URL {
        FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0].appendingPathComponent("profileAvatar.jpg")
    }

    // MARK: - Initialization

    init() {
        name = UserDefaults.standard.string(
            forKey: "profileName"
        ) ?? ""

        email = UserDefaults.standard.string(
            forKey: "profileEmail"
        ) ?? ""

        loadAvatar()
    }

    // MARK: - Update Avatar

    func updateAvatar(_ data: Data) {
        guard let image = UIImage(data: data),
              let compressedData = image.jpegData(
                compressionQuality: 0.7
              ) else {
            return
        }

        do {
            try compressedData.write(
                to: avatarURL,
                options: .atomic
            )

            avatarData = compressedData
        } catch {
            print("Unable to save avatar: \(error)")
        }
    }

    // MARK: - Remove Avatar

    func removeAvatar() {
        do {
            if FileManager.default.fileExists(
                atPath: avatarURL.path
            ) {
                try FileManager.default.removeItem(
                    at: avatarURL
                )
            }

            avatarData = nil
        } catch {
            print("Unable to remove avatar: \(error)")
        }
    }

    // MARK: - Load Avatar

    private func loadAvatar() {
        avatarData = try? Data(contentsOf: avatarURL)
    }
}

