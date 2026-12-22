import SwiftUI

/// Renders the OTD app icon: a 3x3 grid of colorful squares representing photos.
/// Use this view to generate the app icon assets for Xcode.
/// 
/// To export as app icon:
/// 1. Open this view in a preview or as a standalone SwiftUI view
/// 2. Use Xcode's asset catalog to create app icon slots
/// 3. Or render this view to a 1024x1024 PNG and add it to Assets.xcassets
struct AppIconView: View {
    private let colors: [Color] = [
        Color(red: 1.0, green: 0.42, blue: 0.42),  // red
        Color(red: 0.31, green: 0.80, blue: 0.77), // teal
        Color(red: 1.0, green: 0.79, blue: 0.34),  // yellow
        Color(red: 0.66, green: 0.90, blue: 0.81), // mint
        Color(red: 1.0, green: 0.62, blue: 0.11),  // orange
        Color(red: 0.45, green: 0.73, blue: 1.0),  // blue
        Color(red: 0.99, green: 0.80, blue: 0.43), // gold
        Color(red: 0.68, green: 0.84, blue: 0.51), // green
        Color(red: 0.88, green: 0.44, blue: 0.33), // coral
    ]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)

    var body: some View {
        ZStack {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.12, green: 0.12, blue: 0.16), Color(red: 0.18, green: 0.18, blue: 0.24)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(22)

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(0..<9, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 6)
                        .fill(colors[index])
                        .aspectRatio(1, contentMode: .fit)
                }
            }
            .padding(40)
        }
        .frame(width: 1024, height: 1024)
    }
}

#Preview {
    AppIconView()
        .frame(width: 200, height: 200)
}
