import Foundation
import Photos
import UIKit

/// Service responsible for all PhotoKit interactions.
/// Fetches assets matching the current day/month across all years,
/// requests authorization, and deletes selected assets.
@MainActor
final class PhotoLibraryService: ObservableObject {
    private let photoManager = PHCachingImageManager()

    // MARK: - Authorization

    var authorizationStatus: PHAuthorizationStatus {
        PHPhotoLibrary.authorizationStatus(for: .readWrite)
    }

    func requestAuthorization() async -> PHAuthorizationStatus {
        await PHPhotoLibrary.requestAuthorization(for: .readWrite)
    }

    // MARK: - Fetching

    /// Fetches all assets whose creationDate matches today's day AND month, across all years.
    /// Returns assets grouped by year, sorted descending.
    func fetchOnThisDayAssets() -> [YearSection] {
        let calendar = Calendar.current
        let today = Date()
        let targetDay = calendar.component(.day, from: today)
        let targetMonth = calendar.component(.month, from: today)

        let fetchOptions = PHFetchOptions()
        fetchOptions.includeHiddenAssets = false
        fetchOptions.includeAssetSourceTypes = [.typeUserLibrary]
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]

        let allAssets = PHAsset.fetchAssets(with: .image, options: fetchOptions)
        let videosFetch = PHAsset.fetchAssets(with: .video, options: fetchOptions)

        var matchingAssets: [PhotoAsset] = []

        // Fetch images
        allAssets.enumerateObjects { asset, _, _ in
            if let creationDate = asset.creationDate {
                let comps = calendar.dateComponents([.day, .month], from: creationDate)
                if comps.day == targetDay && comps.month == targetMonth {
                    let year = calendar.component(.year, from: creationDate)
                    matchingAssets.append(PhotoAsset(
                        id: asset.localIdentifier,
                        asset: asset,
                        year: year,
                        creationDate: creationDate
                    ))
                }
            }
        }

        // Fetch videos
        videosFetch.enumerateObjects { asset, _, _ in
            if let creationDate = asset.creationDate {
                let comps = calendar.dateComponents([.day, .month], from: creationDate)
                if comps.day == targetDay && comps.month == targetMonth {
                    let year = calendar.component(.year, from: creationDate)
                    matchingAssets.append(PhotoAsset(
                        id: asset.localIdentifier,
                        asset: asset,
                        year: year,
                        creationDate: creationDate
                    ))
                }
            }
        }

        // Group by year
        let grouped = Dictionary(grouping: matchingAssets) { $0.year }
        var sections: [YearSection] = []
        for (year, assets) in grouped {
            let sorted = assets.sorted { $0.creationDate > $1.creationDate }
            sections.append(YearSection(year: year, assets: sorted))
        }
        sections.sort { $0.year > $1.year }
        return sections
    }

    // MARK: - Thumbnails

    /// Requests a thumbnail for a given asset. Network access is allowed for iCloud assets.
    func requestThumbnail(for asset: PHAsset, targetSize: CGSize, completion: @escaping (UIImage?) -> Void) -> PHImageRequestID {
        let options = PHImageRequestOptions()
        options.deliveryMode = .opportunistic
        options.isNetworkAccessAllowed = true
        options.resizeMode = .fast

        return photoManager.requestImage(
            for: asset,
            targetSize: targetSize,
            contentMode: .aspectFill,
            options: options,
            resultHandler: { image, _ in
                completion(image)
            }
        )
    }

    func cancelRequest(_ requestID: PHImageRequestID) {
        photoManager.cancelImageRequest(requestID)
    }

    // MARK: - Deletion

    /// Deletes the given assets from the photo library.
    /// Returns true on success, false if the user denied or an error occurred.
    func deleteAssets(_ assets: [PHAsset]) async -> Bool {
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.deleteAssets(assets as NSFastEnumeration)
            }
            return true
        } catch {
            return false
        }
    }
}
