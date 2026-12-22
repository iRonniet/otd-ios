import SwiftUI

struct OnThisDayTimelineView: View {
    @ObservedObject var viewModel: OnThisDayViewModel
    @State private var columnCount = 3
    @State private var previewAsset: PhotoAsset?

    private var gridColumns: [GridItem] {
        Array(repeating: GridItem(.adaptive(minimum: 100), spacing: 4), count: columnCount)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Selection counter and delete button
            if viewModel.selectedCount > 0 {
                HStack {
                    Text("\(viewModel.selectedCount) geselecteerd")
                        .font(.headline)
                        .accessibilityLabel("\(viewModel.selectedCount) items geselecteerd")
                    Spacer()
                    Button("Verwijder selectie", role: .destructive) {
                        viewModel.confirmDelete()
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityLabel("Verwijder \(viewModel.selectedCount) geselecteerde items")
                }
                .padding()
                .background(Color(UIColor.systemBackground))
            }

            if viewModel.isLoading {
                ProgressView("Foto's laden...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(viewModel.sections) { section in
                        Section(header: Text(String(section.year))
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)) {
                            LazyVGrid(columns: gridColumns, spacing: 4) {
                                ForEach(section.assets) { photoAsset in
                                    PhotoThumbnailView(
                                        photoAsset: photoAsset,
                                        isSelected: viewModel.selectedAssets.contains(photoAsset.id),
                                        onTap: {
                                            previewAsset = photoAsset
                                        },
                                        onLongPress: {
                                            viewModel.toggleSelection(photoAsset)
                                        },
                                        thumbnailProvider: { asset, size, completion in
                                            viewModel.thumbnail(for: asset, size: size, completion: completion)
                                        },
                                        onCancel: { id in
                                            viewModel.cancelThumbnailRequest(id)
                                        }
                                    )
                                }
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .fullScreenCover(item: $previewAsset) { photoAsset in
            FullScreenPhotoView(
                photoAsset: photoAsset,
                isSelected: viewModel.selectedAssets.contains(photoAsset.id),
                onToggleSelection: {
                    viewModel.toggleSelection(photoAsset)
                },
                onDismiss: {
                    previewAsset = nil
                },
                imageProvider: { asset, size, completion in
                    viewModel.thumbnail(for: asset, size: size, completion: completion)
                },
                onCancel: { id in
                    viewModel.cancelThumbnailRequest(id)
                }
            )
        }
    }
}

#Preview {
    OnThisDayTimelineView(viewModel: OnThisDayViewModel())
}
