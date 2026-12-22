import SwiftUI

struct OnThisDayTimelineView: View {
    @ObservedObject var viewModel: OnThisDayViewModel
    @State private var columnCount = 3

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
    }
}

#Preview {
    OnThisDayTimelineView(viewModel: OnThisDayViewModel())
}
