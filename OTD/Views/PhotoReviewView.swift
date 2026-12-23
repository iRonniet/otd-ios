import SwiftUI
import Photos

/// Full-screen photo review view with swipe navigation.
/// Top overlay: date + progress counter.
/// Bottom overlay: Delete/Keep buttons.
struct PhotoReviewView: View {
    @ObservedObject var viewModel: OnThisDayViewModel

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let photo = viewModel.currentPhoto {
                TabView(selection: Binding(
                    get: { viewModel.currentIndex },
                    set: { viewModel.goToPhoto($0) }
                )) {
                    ForEach(Array(viewModel.allPhotos.enumerated()), id: \.element.id) { index, photoAsset in
                        ReviewPhotoPage(
                            photoAsset: photoAsset,
                            imageProvider: { asset, size, completion in
                                viewModel.image(for: asset, size: size, completion: completion)
                            },
                            onCancel: { id in
                                viewModel.cancelImageRequest(id)
                            }
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }

            // Top overlay: date + progress
            VStack {
                HStack {
                    if let photo = viewModel.currentPhoto {
                        Text(formattedDate(photo.creationDate))
                            .font(.headline)
                            .foregroundStyle(.white)
                            .shadow(radius: 2)
                    }
                    Spacer()
                    Text(viewModel.progressText)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.5))
                        .cornerRadius(8)
                }
                .padding()
                Spacer()
            }

            // Bottom overlay: action buttons
            VStack {
                Spacer()
                HStack(spacing: 24) {
                    Button("Verwijder") {
                        viewModel.markAsDeleted()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .controlSize(.large)
                    .accessibilityLabel("Markeer deze foto als te verwijderen")

                    Button("Behoud") {
                        viewModel.markAsKept()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    .controlSize(.large)
                    .accessibilityLabel("Markeer deze foto als te behouden")
                }
                .padding(.bottom, 32)
            }
        }
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = Locale(identifier: "nl_NL")
        return formatter.string(from: date)
    }
}

/// Single photo page within the TabView.
private struct ReviewPhotoPage: View {
    let photoAsset: PhotoAsset
    let imageProvider: (PHAsset, CGSize, @escaping (UIImage?) -> Void) -> PHImageRequestID
    let onCancel: (PHImageRequestID) -> Void

    @State private var image: UIImage?
    @State private var requestID: PHImageRequestID = PHInvalidImageRequestID
    @State private var scale: CGFloat = 1.0

    var body: some View {
        Group {
            if let uiImage = image {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .scaleEffect(scale)
                    .gesture(MagnificationGesture().onChanged { scale = $0 })
            } else {
                ProgressView()
                    .tint(.white)
            }
        }
        .task {
            let targetSize = CGSize(width: 4000, height: 4000)
            requestID = imageProvider(photoAsset.asset, targetSize) { uiImage in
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
