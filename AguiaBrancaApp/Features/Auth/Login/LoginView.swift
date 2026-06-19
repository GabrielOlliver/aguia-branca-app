import SwiftUI

// MARK: - LoginView

struct LoginView: View {

    @EnvironmentObject private var router: AppRouter

    /// @StateObject: a View é dona do ciclo de vida da ViewModel.
    @StateObject private var viewModel: LoginViewModel

    // MARK: - Local UI State

    @FocusState private var focusedField: Field?

    private enum Field { case email, password }

    // MARK: - Init

    /// Inicializador customizado necessário para injetar
    /// o callback do router antes da criação do @StateObject.
    init(router: AppRouter) {
        _viewModel = StateObject(
            wrappedValue: LoginViewModel(
                onLoginSuccess: { user in
                    router.didLogin(user: user)
                }
            )
        )
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            backgroundGradient

            ScrollView {
                VStack(spacing: 0) {
                    Spacer().frame(height: 60)
                    logoSection
                    Spacer().frame(height: 48)
                    formSection
                    Spacer().frame(height: 24)
                    signInButton
                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 28)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .ignoresSafeArea()
        .alert(
            "Erro ao entrar",
            isPresented: .constant(viewModel.errorMessage != nil),
            actions: {
                Button("OK") { viewModel.clearError() }
            },
            message: {
                Text(viewModel.errorMessage ?? "")
            }
        )
    }

    // MARK: - Subviews

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color(red: 0.05, green: 0.10, blue: 0.25),
                Color(red: 0.02, green: 0.05, blue: 0.15)
            ],
            startPoint: .topLeading,
            endPoint:   .bottomTrailing
        )
    }

    private var logoSection: some View {
        VStack(spacing: 12) {
            
            Image(systemName: "bird.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 64, height: 64)
                .foregroundStyle(.white)

            Text("Águia Branca")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("Gestão de Inovação")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.65))
        }
    }

    private var formSection: some View {
        VStack(spacing: 16) {
            // Email
            VStack(alignment: .leading, spacing: 6) {
                Text("E-mail corporativo")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))

                HStack {
                    Image(systemName: "envelope")
                        .foregroundStyle(.white.opacity(0.5))
                        .frame(width: 20)

                    TextField("seu@email.com.br", text: $viewModel.email)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .foregroundStyle(.white)
                        .focused($focusedField, equals: .email)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .password }
                        .onChange(of: viewModel.email) { _, _ in
                            viewModel.clearError()
                        }
                }
                .padding(14)
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.white.opacity(0.15), lineWidth: 1)
                )
            }

            // Senha
            VStack(alignment: .leading, spacing: 6) {
                Text("Senha")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))

                HStack {
                    Image(systemName: "lock")
                        .foregroundStyle(.white.opacity(0.5))
                        .frame(width: 20)

                    SecureField("••••••••", text: $viewModel.password)
                        .foregroundStyle(.white)
                        .focused($focusedField, equals: .password)
                        .submitLabel(.done)
                        .onSubmit {
                            focusedField = nil
                            Task { await viewModel.signIn() }
                        }
                        .onChange(of: viewModel.password) { _, _ in
                            viewModel.clearError()
                        }
                }
                .padding(14)
                .background(.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.white.opacity(0.15), lineWidth: 1)
                )
            }
        }
    }

    private var signInButton: some View {
        Button {
            focusedField = nil
            Task { await viewModel.signIn() }
        } label: {
            ZStack {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Entrar")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(
                            Color(red: 0.05, green: 0.10, blue: 0.25)
                        )
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(viewModel.isLoading ? .white.opacity(0.4) : .white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .disabled(viewModel.isLoading)
    }
}
