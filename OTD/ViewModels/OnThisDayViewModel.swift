import Foundation
import Photos
import UIKit

/// ViewModel for the On This Day timeline.
/// Manages state for authorization, fetched sections, selection, and deletion.
@MainActor
final class OnThisDayViewModel: ObservableObject {
    @Published var authorizationStatus: PHAuthorizationStatus = .notDetermined
    @Published var sections: [YearSection] = []
    @Published var selectedAssets: Set<String> = []
    @Published var isLoading = false
    @Published var showDeleteConfirmation = false
    @Published var deleteErrorMessage: String?
    @Published var showSuccessMessage = false

    private let photoService: PhotoLibraryService

    init(photoService: PhotoLibraryService = PhotoLibraryService()) {
        self.photoService = photoService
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
        sections = photoService.fetchOnThisDayAssets()
        selectedAssets.removeAll()
    }

    // MARK: - Selection

    func toggleSelection(_ asset: PhotoAsset) {
        if selectedAssets.contains(asset.id) {
            selectedAssets.remove(asset.id)
        } else {
            selectedAssets.insert(asset.id)
        }
    }

    func clearSelection() {
        selectedAssets.removeAll()
    }

    var selectedCount: Int {
        selectedAssets.count
    }

    // MARK: - Deletion

    func confirmDelete() {
        showDeleteConfirmation = true
    }

    func cancelDelete() {
        showDeleteConfirmation = false
    }

    func deleteSelected() async {
        showDeleteConfirmation = false
        isLoading = true
        defer { isLoading = false }

        let assetsToDelete = sections.flatMap { $0.assets }
            .filter { selectedAssets.contains($0.id) }
            .map { $0.asset }

        let success = await photoService.deleteAssets(assetsToDelete)
        if success {
            selectedAssets.removeAll()
            showSuccessMessage = true
            loadAssets()
        } else {
            deleteErrorMessage = "Verwijderen mislukt of geannuleerd door gebruiker."
        }
    }

    func dismissSuccess() {
        showSuccessMessage = false
    }

    func dismissError() {
        deleteErrorMessage = nil
    }

    // MARK: - Thumbnails

    func thumbnail(for asset: PHAsset, size: CGSize, completion: @escaping (UIImage?) -> Void) -> PHImageRequestID {
        photoService.requestThumbnail(for: asset, targetSize: size, completion: completion)
    }

    func cancelThumbnailRequest(_ id: PHImageRequestID) {
        photoService.cancelRequest(id)
    }
}
