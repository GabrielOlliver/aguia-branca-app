import SwiftUI

struct StrategiesPlaceholderView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "target")
                    .font(.system(size: 48))
                    .foregroundStyle(.tertiary)
                Text("Estratégias")
                    .font(.headline)
                Text("Disponível em breve")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Estratégias")
        }
    }
}
