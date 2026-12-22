import Foundation
import Photos

/// Model representing a photo asset grouped by year for the "On This Day" timeline.
struct PhotoAsset: Identifiable, Equatable {
    let id: String
    let asset: PHAsset
    let year: Int
    let creationDate: Date

    static func == (lhs: PhotoAsset, rhs: PhotoAsset) -> Bool {
        lhs.id == rhs.id
    }
}

/// Groups photo assets by year for sectioned display in the timeline.
struct YearSection: Identifiable {
    let year: Int
    let assets: [PhotoAsset]

    var id: Int { year }
}
