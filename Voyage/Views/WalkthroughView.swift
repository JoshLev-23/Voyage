import SwiftUI

/// A short explainer shown once, right after onboarding, covering the two
/// mechanics that aren't obvious from the UI alone: storms and anchoring.
struct WalkthroughView: View {
    @EnvironmentObject private var store: Store
    @State private var page = 0

    private let pages: [WalkthroughPage] = [
        WalkthroughPage(
            icon: "cloud.bolt.rain.fill",
            tint: .voyageDanger,
            title: "Stay the Course",
            message: "Leaving the app mid-voyage triggers a storm, and the trip is logged as stormed. Stay in the app until you arrive."
        ),
        WalkthroughPage(
            icon: "anchor",
            tint: .voyageAccent,
            title: "Long Voyage? Drop Anchor",
            message: "Voyages over an hour can be anchored — safely pause and pick up right where you left off, even after fully closing the app."
        ),
        WalkthroughPage(
            icon: "trophy.fill",
            tint: .yellow,
            title: "Collect As You Sail",
            message: "Unlock new boats, porthole views, and achievements the more you voyage. Check the Fleet tab and the trophy icon on Home."
        )
    ]

    var body: some View {
        ZStack {
            OceanBackground()

            VStack(spacing: 24) {
                TabView(selection: $page) {
                    ForEach(pages.indices, id: \.self) { index in
                        pageView(pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))

                Button(action: advance) {
                    Text(page == pages.count - 1 ? "Let's Set Sail" : "Next")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.borderedProminent)
                .tint(.voyageAccent)
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
        }
    }

    private func pageView(_ page: WalkthroughPage) -> some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: page.icon)
                .font(.system(size: 60))
                .foregroundStyle(page.tint)
            Text(page.title)
                .font(.title.weight(.bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text(page.message)
                .font(.body)
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
            Spacer()
            Spacer()
        }
    }

    private func advance() {
        if page < pages.count - 1 {
            withAnimation { page += 1 }
        } else {
            store.hasSeenWalkthrough = true
        }
    }
}

private struct WalkthroughPage {
    let icon: String
    let tint: Color
    let title: String
    let message: String
}
