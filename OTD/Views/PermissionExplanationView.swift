import SwiftUI

struct PermissionExplanationView: View {
    @ObservedObject var viewModel: OnThisDayViewModel

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 64))
                .foregroundStyle(.tint)
                .accessibilityHidden(true)

            Text("Toegang tot foto's nodig")
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)

            Text("OTD heeft volledige toegang tot je fotobibliotheek nodig om foto's en video's van deze dag uit vroegere jaren te vinden, tonen en verwijderen.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            if viewModel.authorizationStatus == .denied || viewModel.authorizationStatus == .restricted {
                Button("Open Instellingen") {
                    viewModel.openSettings()
                }
                .buttonStyle(.borderedProminent)
                .accessibilityLabel("Open instellingen om fototoegang toe te staan")
            } else {
                Button("Geef Toegang") {
                    Task {
                        await viewModel.requestAuthorization()
                    }
                }
                .buttonStyle(.borderedProminent)
                .accessibilityLabel("Geef de app toestemming om je fotobibliotheek te lezen")
            }
        }
        .padding()
    }
}

#Preview {
    PermissionExplanationView(viewModel: OnThisDayViewModel())
}
