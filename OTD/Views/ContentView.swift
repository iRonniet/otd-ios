import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = OnThisDayViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if !viewModel.hasFullAccess {
                    PermissionExplanationView(viewModel: viewModel)
                } else if viewModel.isLoading && viewModel.allPhotos.isEmpty {
                    ProgressView("Foto's laden...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.allPhotos.isEmpty {
                    EmptyStateView(message: "Geen foto's op deze dag in vroegere jaren")
                } else if viewModel.showSummary {
                    ReviewSummaryView(viewModel: viewModel)
                } else {
                    PhotoReviewView(viewModel: viewModel)
                }
            }
            .navigationTitle("OTD")
            .navigationBarHidden(viewModel.hasFullAccess && !viewModel.allPhotos.isEmpty)
            .task {
                if viewModel.hasFullAccess && viewModel.allPhotos.isEmpty {
                    viewModel.loadAssets()
                }
            }
            .confirmationDialog(
                "Foto's verwijderen?",
                isPresented: $viewModel.showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Verwijder \(viewModel.deletedPhotos.count) foto('s)", role: .destructive) {
                    Task {
                        await viewModel.deleteMarkedAssets()
                    }
                }
                Button("Annuleren", role: .cancel) {
                    viewModel.cancelDeleteAll()
                }
            } message: {
                Text("Dit verwijdert \(viewModel.deletedPhotos.count) foto('s) definitief uit je bibliotheek. Dit kan niet ongedaan worden gemaakt.")
            }
            .alert("Verwijderd", isPresented: $viewModel.showSuccessMessage) {
                Button("OK") {
                    viewModel.dismissSuccess()
                }
            } message: {
                Text("De gemarkeerde foto('s) zijn verwijderd.")
            }
            .alert("Fout", isPresented: Binding(
                get: { viewModel.deleteErrorMessage != nil },
                set: { if !$0 { viewModel.dismissError() } }
            )) {
                Button("OK") {
                    viewModel.dismissError()
                }
            } message: {
                Text(viewModel.deleteErrorMessage ?? "")
            }
        }
    }
}

#Preview {
    ContentView()
}
