import SwiftUI
import Photos

/// Summary screen shown after all photos are reviewed.
/// Displays thumbnails of all photos with visual distinction between
/// kept (green border) and deleted (red border with overlay).
/// Includes an "OK, ziet er goed uit" button.
struct ReviewSummaryView: View {
    @ObservedObject var viewModel: OnThisDayViewModel

    private let columns = Array(repeating: GridItem(.adaptive(minimum: 100), spacing: 8), count: 3)

    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 8) {
                Text("Beoordeling voltooid")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("\(viewModel.keptPhotos.count) behouden · \(viewModel.deletedPhotos.count) te verwijderen")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding()

            Divider()

            // Thumbnail grid
            ScrollView {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(viewModel.allPhotos) { photo in
                        SummaryThumbnail(
                            photo: photo,
                            isKept: viewModel.keptAssets.contains(photo.id),
                            isDeleted: viewModel.deletedAssets.contains(photo.id),
                            imageProvider: { asset, size, completion in
                                viewModel.image(for: asset, size: size, completion: completion)
                            },
                            onCancel: { id in
                                viewModel.cancelImageRequest(id)
                            }
                        )
                    }
                }
                .padding()
            }

            Divider()

            // Action buttons
            VStack(spacing: 12) {
                Button("OK, ziet er goed uit") {
                    viewModel.confirmDeleteAll()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .frame(maxWidth: .infinity)
                .accessibilityLabel("Bevestig beoordeling en verwijder gemarkeerde foto's")

                Button("Terug naar beoordeling") {
                    viewModel.returnToReview()
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .frame(maxWidth: .infinity)
                .accessibilityLabel("Ga terug naar de foto beoordeling")
            }
            .padding()
        }
        .navigationTitle("Overzicht")
    }
}

/// Single thumbnail in the summary grid with keep/delete visual distinction.
private struct SummaryThumbnail: View {
    let photo: PhotoAsset
    let isKept: Bool
    let isDeleted: Bool
    let imageProvider: (PHAsset, CGSize, @escaping ( UIImage?) -> Void) -> PHImageRequestID
    let onCancel: (PHImageRequestID) -> Void

    @State private var image: UIImage?
    @State private var requestID: PHImageRequestID = PHInvalidImageRequestID

    var body: some View {
        ZStack {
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
            .frame(width: 120, height: 120)
            .clipped()
            .cornerRadius(8)

            // Status overlay
            if isDeleted {
                Color.red.opacity(0.4)
                    .frame(width: 120, height: 120)
                    .cornerRadius(8)
                Image(systemName: "trash.fill")
                    .foregroundStyle(.white)
                    .font(.title2)
                    .shadow(radius: 2)
            } else if isKept {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.title2)
                            .padding(4)
                    }
                }
                .frame(width: 120, height: 120)
            }

            // Border
            RoundedRectangle(cornerRadius: 8)
                .stroke(isDeleted ? Color.red : isKept ? Color.green : Color.clear, lineWidth: 3)
                .frame(width: 120, height: 120)
        }
        .task {
            requestID = imageProvider(photo.asset, CGSize(width: 240, height: 240)) { uiImage in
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
