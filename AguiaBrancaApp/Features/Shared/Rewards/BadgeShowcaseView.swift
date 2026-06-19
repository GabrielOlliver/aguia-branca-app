import SwiftUI

struct BadgeShowcaseView: View {

    let badge: Badge
    let onDismiss: () -> Void

    @State private var scale:   CGFloat = 0.3
    @State private var opacity: Double  = 0
    @State private var confettiVisible = false

    var body: some View {
        ZStack {
            // Fundo escurecido
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 24) {
                // Ícone animado
                ZStack {
                    Circle()
                        .fill(Color.yellow.opacity(0.15))
                        .frame(width: 120, height: 120)

                    Circle()
                        .fill(Color.yellow.opacity(0.25))
                        .frame(width: 90, height: 90)

                    Image(systemName: badge.icon)
                        .font(.system(size: 44))
                        .foregroundStyle(.yellow)
                }
                .scaleEffect(scale)
                .animation(
                    .spring(response: 0.5, dampingFraction: 0.6),
                    value: scale
                )

                VStack(spacing: 8) {
                    Text("🎉 Badge Conquistado!")
                        .font(.title3.bold())
                        .foregroundStyle(.white)

                    Text(badge.displayName)
                        .font(.title2.bold())
                        .foregroundStyle(.yellow)

                    Text(badge.description)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                        .multilineTextAlignment(.center)

                    Text("+\(badge.bonusPoints) coins")
                        .font(.headline)
                        .foregroundStyle(.green)
                        .padding(.top, 4)
                }

                Button("Continuar") { onDismiss() }
                    .font(.headline)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(.yellow)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal, 40)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(red: 0.1, green: 0.1, blue: 0.2))
            )
            .padding(.horizontal, 24)
            .opacity(opacity)
            .animation(.easeIn(duration: 0.2), value: opacity)
        }
        .onAppear {
            scale   = 1.0
            opacity = 1.0
        }
    }
}
