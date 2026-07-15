import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("boatfocus.ambientSound") private var ambientSoundEnabled = true
    @State private var showResetConfirm = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                List {
                    Section {
                        CaptainCard()
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)

                    Section("Voyage") {
                        Toggle(isOn: $ambientSoundEnabled) {
                            Label("Ambient ocean sound", systemImage: "speaker.wave.2.fill")
                        }
                        .tint(.cyan)
                    }
                    .listRowBackground(Color.white.opacity(0.06))

                    Section {
                        Button(role: .destructive) {
                            showResetConfirm = true
                        } label: {
                            Label("Reset All Data", systemImage: "trash.fill")
                        }
                    } footer: {
                        Text("Clears your logbook and fleet progress. This can't be undone.")
                    }
                    .listRowBackground(Color.white.opacity(0.06))

                    if let profile = store.profile {
                        Section("Captain") {
                            aboutRow(icon: "person.fill", title: "Name", value: profile.name)
                        }
                        .listRowBackground(Color.white.opacity(0.06))
                    }

                    Section("About") {
                        aboutRow(icon: "book.closed.fill", title: "Voyages Logged", value: "\(store.voyages.count)")
                        aboutRow(icon: "sparkles", title: "Version", value: "1.0")
                    }
                    .listRowBackground(Color.white.opacity(0.06))
                }
                .scrollContentBackground(.hidden)
                .foregroundStyle(.white)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Text("Settings")
                        .font(.system(size: 22, weight: .thin, design: .rounded))
                        .foregroundStyle(.white)
                        .fixedSize()
                }
                .sharedBackgroundVisibility(.hidden)
            }
            .confirmationDialog(
                "Reset all voyages and fleet progress?",
                isPresented: $showResetConfirm,
                titleVisibility: .visible
            ) {
                Button("Reset Everything", role: .destructive) { store.resetAllData() }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private func aboutRow(icon: String, title: String, value: String) -> some View {
        HStack {
            Label(title, systemImage: icon)
            Spacer()
            Text(value)
                .foregroundStyle(.white.opacity(0.6))
        }
    }
}

private struct CaptainCard: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        HStack(spacing: 16) {
            BoatIconView(kind: store.selectedBoat.icon)
                .frame(width: 48, height: 32)
                .frame(width: 64, height: 64)
                .background(Circle().fill(Color.cyan.opacity(0.25)))

            VStack(alignment: .leading, spacing: 4) {
                Text(store.selectedBoat.name)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("\(store.completedVoyagesCount) voyages • \(store.totalDistanceSailed) nm sailed")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))
            }

            Spacer()
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 18).fill(Color.white.opacity(0.06)))
        .padding(.vertical, 4)
    }
}
