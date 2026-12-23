import Foundation
import Photos
import UIKit

/// ViewModel for the On This Day photo review.
/// Manages authorization, photo fetching, review state (delete/keep),
/// and swipe navigation between photos.
@MainActor
final class OnThisDayViewModel: ObservableObject {
    @Published var authorizationStatus: PHAuthorizationStatus = .notDetermined
    @Published var allPhotos: [PhotoAsset] = []
    @Published var currentIndex = 0
    @Published var reviewedAssets: Set<String> = []
    @Published var deletedAssets: Set<String> = []
    @Published var keptAssets: Set<String> = []
    @Published var isLoading = false
    @Published var showDeleteConfirmation = false
    @Published var deleteErrorMessage: String?
    @Published var showSuccessMessage = false
    @Published var showSummary = false

    private let photoService: PhotoLibraryService

    init() {
        self.photoService = PhotoLibraryService()
        self.authorizationStatus = photoService.authorizationStatus
    }

    // MARK: - Authorization

    var hasFullAccess: Bool {
        authorizationStatus == .authorized || authorizationStatus == .limited
    }

    func requestAuthorization() async {
        let status = await photoService.requestAuthorization()
        authorizationStatus = status
        if status == .authorized || status == .limited {
            loadAssets()
        }
    }

    func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    // MARK: - Loading

    func loadAssets() {
        isLoading = true
        defer { isLoading = false }
        let sections = photoService.fetchOnThisDayAssets()
        allPhotos = sections.flatMap { $0.assets }.sorted { $0.creationDate > $1.creationDate }
        currentIndex = 0
        reviewedAssets.removeAll()
        deletedAssets.removeAll()
        keptAssets.removeAll()
        showSummary = false
    }

    // MARK: - Review state

    var currentPhoto: PhotoAsset? {
        guard currentIndex >= 0 && currentIndex < allPhotos.count else { return nil }
        return allPhotos[currentIndex]
    }

    var totalPhotos: Int {
        allPhotos.count
    }

    var reviewedCount: Int {
        reviewedAssets.count
    }

    var progressPercentage: Int {
        guard totalPhotos > 0 else { return 0 }
        return Int((Double(reviewedCount) / Double(totalPhotos)) * 100)
    }

    var progressText: String {
        "\(reviewedCount)/\(totalPhotos) \(progressPercentage)%"
    }

    var allReviewed: Bool {
        totalPhotos > 0 && reviewedCount == totalPhotos
    }

    // MARK: - Review actions

    func markAsKept() {
        guard let photo = currentPhoto else { return }
        keptAssets.insert(photo.id)
        reviewedAssets.insert(photo.id)
        advanceOrShowSummary()
    }

    func markAsDeleted() {
        guard let photo = currentPhoto else { return }
        deletedAssets.insert(photo.id)
        reviewedAssets.insert(photo.id)
        advanceOrShowSummary()
    }

    private func advanceOrShowSummary() {
        if currentIndex < allPhotos.count - 1 {
            currentIndex += 1
        } else {
            showSummary = true
        }
    }

    func goToPhoto(_ index: Int) {
        guard index >= 0 && index < allPhotos.count else { return }
        currentIndex = index
    }

    func returnToReview() {
        showSummary = false
        // Go to first unreviewed photo, or last photo
        if let firstUnreviewed = allPhotos.firstIndex(where: { !reviewedAssets.contains($0.id) }) {
            currentIndex = firstUnreviewed
        } else {
            currentIndex = allPhotos.count - 1
        }
    }

    // MARK: - Deletion

    func confirmDeleteAll() {
        showDeleteConfirmation = true
    }

    func cancelDeleteAll() {
        showDeleteConfirmation = false
    }

    func deleteMarkedAssets() async {
        showDeleteConfirmation = false
        isLoading = true
        defer { isLoading = false }

        let assetsToDelete = allPhotos
            .filter { deletedAssets.contains($0.id) }
            .map { $0.asset }

        guard !assetsToDelete.isEmpty else {
            showSuccessMessage = true
            return
        }

        let success = await photoService.deleteAssets(assetsToDelete)
        if success {
            showSuccessMessage = true
        } else {
            deleteErrorMessage = "Verwijderen mislukt of geannuleerd door gebruiker."
        }
    }

    func dismissSuccess() {
        showSuccessMessage = false
        loadAssets()
    }

    func dismissError() {
        deleteErrorMessage = nil
    }

    // MARK: - Image loading

    func image(for asset: PHAsset, size: CGSize, completion: @escaping (UIImage?) -> Void) -> PHImageRequestID {
        photoService.requestThumbnail(for: asset, targetSize: size, completion: completion)
    }

    func cancelImageRequest(_ id: PHImageRequestID) {
        photoService.cancelRequest(id)
    }

    // MARK: - Summary data

    var keptPhotos: [PhotoAsset] {
        allPhotos.filter { keptAssets.contains($0.id) }
    }

    var deletedPhotos: [PhotoAsset] {
        allPhotos.filter { deletedAssets.contains($0.id) }
    }
}
