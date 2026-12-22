import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = OnThisDayViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if !viewModel.hasFullAccess {
                    PermissionExplanationView(viewModel: viewModel)
                } else if viewModel.sections.isEmpty && !viewModel.isLoading {
                    EmptyStateView(message: "Geen foto's op deze dag in vroegere jaren")
                } else {
                    OnThisDayTimelineView(viewModel: viewModel)
                }
            }
            .navigationTitle("OTD")
            .task {
                if viewModel.hasFullAccess {
                    viewModel.loadAssets()
                }
            }
            .confirmationDialog(
                "Weet je het zeker?",
                isPresented: $viewModel.showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Verwijder \(viewModel.selectedCount) item(s)", role: .destructive) {
                    Task {
                        await viewModel.deleteSelected()
                    }
                }
                Button("Annuleren", role: .cancel) {
                    viewModel.cancelDelete()
                }
            } message: {
                Text("Dit verwijdert \(viewModel.selectedCount) foto('s)/video('s) permanently uit je bibliotheek. Dit kan niet ongedaan worden gemaakt.")
            }
            .alert("Verwijderd", isPresented: $viewModel.showSuccessMessage) {
                Button("OK") {
                    viewModel.dismissSuccess()
                }
            } message: {
                Text("De geselecteerde items zijn verwijderd.")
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
