import SwiftUI
import Photos

/// Full-screen photo preview. Shows the asset at full resolution.
/// Includes a select/deselect button.
struct FullScreenPhotoView: View {
    let photoAsset: PhotoAsset
    let isSelected: Bool
    let onToggleSelection: () -> Void
    let onDismiss: () -> Void
    let imageProvider: (PHAsset, CGSize, @escaping (UIImage?) -> Void) -> PHImageRequestID
    let onCancel: (PHImageRequestID) -> Void

    @State private var fullImage: UIImage?
    @State private var requestID: PHImageRequestID = PHInvalidImageRequestID
    @State private var scale: CGFloat = 1.0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            Group {
                if let uiImage = fullImage {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .scaleEffect(scale)
                        .gesture(MagnificationGesture().onChanged { scale = $0 })
                } else {
                    ProgressView("Laden...")
                        .tint(.white)
                }
            }

            VStack {
                Spacer()
                HStack {
                    Button("Sluiten") {
                        onDismiss()
                    }
                    .foregroundStyle(.white)
                    .accessibilityLabel("Sluit preview")

                    Spacer()

                    Button(isSelected ? "Deselecteer" : "Selecteer") {
                        onToggleSelection()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(isSelected ? .red : .accentColor)
                    .accessibilityLabel(isSelected ? "Deselecteer deze foto" : "Selecteer deze foto")
                }
                .padding()
            }
        }
        .task {
            let targetSize = CGSize(width: 10000, height: 10000)
            requestID = imageProvider(photoAsset.asset, targetSize) { uiImage in
                self.fullImage = uiImage
            }
        }
        .onDisappear {
            if requestID != PHInvalidImageRequestID {
                onCancel(requestID)
            }
        }
    }
}
