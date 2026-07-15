import SwiftUI

/// First-launch setup — collects just a captain name so the app can
/// personalize the logbook. Shown once; see Store.hasCompletedOnboarding.
struct OnboardingView: View {
    @EnvironmentObject private var store: Store
    @State private var name = ""
    @FocusState private var isNameFocused: Bool

    var body: some View {
        ZStack {
            OceanBackground()

            VStack(spacing: 28) {
                Spacer(minLength: 20)

                VStack(spacing: 10) {
                    Image(systemName: "sailboat.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.white)
                    Text("Welcome Aboard")
                        .font(.system(size: 30, weight: .thin, design: .rounded))
                        .foregroundStyle(.white)
                    Text("What should we call you, Captain?")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.75))
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Captain's Name")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.7))
                    TextField("", text: $name, prompt: Text("Jane Sparrow").foregroundStyle(.white.opacity(0.35)))
                        .textContentType(.name)
                        .textInputAutocapitalization(.words)
                        .focused($isNameFocused)
                        .submitLabel(.done)
                        .onSubmit(submit)
                        .foregroundStyle(.white)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.08)))
                }
                .padding(.horizontal, 28)

                Spacer()

                Button(action: submit) {
                    Text("Set Sail")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.borderedProminent)
                .tint(.voyageAccent)
                .disabled(!isValid)
                .opacity(isValid ? 1 : 0.5)
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
        }
        .onAppear { isNameFocused = true }
    }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func submit() {
        guard isValid else { return }
        store.completeOnboarding(name: name)
    }
}
