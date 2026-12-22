import SwiftUI
import Photos

struct PhotoThumbnailView: View {
    let photoAsset: PhotoAsset
    let isSelected: Bool
    let onTap: () -> Void
    let thumbnailProvider: (PHAsset, CGSize, @escaping (UIImage?) -> Void) -> PHImageRequestID
    let onCancel: (PHImageRequestID) -> Void

    @State private var image: UIImage?
    @State private var requestID: PHImageRequestID = PHInvalidImageRequestID

    private let thumbnailSize = CGSize(width: 200, height: 200)

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Group {
                if let uiImage = image {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    Rectangle()
                        .fill(Color.secondary.opacity(0.2))
                        .overlay(ProgressView())
                }
            }
            .frame(width: 100, height: 100)
            .clipped()
            .cornerRadius(4)

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.white)
                    .background(Circle().fill(Color.accentColor))
                    .font(.system(size: 20))
                    .padding(4)
                    .accessibilityLabel("Geselecteerd")
            }
        }
        .onTapGesture {
            onTap()
        }
        .accessibilityLabel(isSelected ? "Foto van \(photoAsset.year), geselecteerd. Tik om deselecteren." : "Foto van \(photoAsset.year). Tik om selecteren.")
        .accessibilityAddTraits(.isButton)
        .task {
            requestID = thumbnailProvider(photoAsset.asset, thumbnailSize) { uiImage in
                self.image = uiImage
            }
        }
        .onDisappear {
            if requestID != PHInvalidImageRequestID {
                onCancel(requestID)
            }
        }
    }
}

#if DEBUG
#Preview {
    PhotoThumbnailView(
        photoAsset: PhotoAsset(
            id: "test",
            asset: PHAsset.forLocalIdentifier("preview", options: nil).firstObject!,
            year: 2020,
            creationDate: Date()
        ),
        isSelected: false,
        onTap: {},
        thumbnailProvider: { _, _, _ in PHInvalidImageRequestID },
        onCancel: { _ in }
    )
}
#endif
