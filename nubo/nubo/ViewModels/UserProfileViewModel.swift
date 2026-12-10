import Foundation
import Observation
import UIKit

@MainActor
@Observable
final class UserProfileViewModel {
    private let repository: any SessionRepository
    private(set) var profile: UserProfile?
    private(set) var avatar: UIImage?
    private(set) var isSaving = false
    var errorMessage: String?

    init(repository: any SessionRepository) {
        self.repository = repository
    }

    var displayName: String {
        guard let profile else { return "Meu perfil" }
        let name = profile.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? profile.email : name
    }

    func load() async {
        do {
            profile = try await repository.currentUser()
            avatar = profile?.avatarData.flatMap(UIImage.init(data:))
        } catch {
            errorMessage = "Não foi possível carregar seu perfil."
        }
    }

    func savePhoto(_ data: Data) async {
        guard !isSaving else { return }
        isSaving = true
        defer { isSaving = false }
        do {
            guard var current = try await repository.currentUser() else {
                throw WalletDatabaseError.notFound("o perfil")
            }
            guard current.id == profile?.id else {
                throw WalletDatabaseError.invalidInput("A sessão mudou. Abra novamente seu perfil.")
            }
            guard let image = UIImage(data: data), image.size.width > 0, image.size.height > 0 else {
                throw WalletDatabaseError.invalidInput("Escolha uma imagem válida.")
            }
            let scale = min(1, 1024 / max(image.size.width, image.size.height))
            let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            let resized = UIGraphicsImageRenderer(size: size, format: format).image { _ in
                image.draw(in: CGRect(origin: .zero, size: size))
            }
            guard let jpeg = resized.jpegData(compressionQuality: 0.8) else {
                throw WalletDatabaseError.invalidInput("Não foi possível preparar a foto.")
            }
            try Task.checkCancellation()
            current.avatarData = jpeg
            let saved = try await repository.updateProfile(current)
            profile = saved
            avatar = resized
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
