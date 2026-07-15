import SwiftUI

struct LogbookView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                List {
                    Section {
                        HStack {
                            StatTile(value: "\(store.completedVoyagesCount)", label: "Voyages")
                            StatTile(value: "\(store.totalDistanceSailed)", label: "NM Sailed")
                            StatTile(value: "\(store.currentStreak)", label: "Day Streak")
                        }
                        .listRowInsets(EdgeInsets())
                        .padding(.vertical, 8)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    Section {
                        LogbookTrendsView(voyages: store.voyages)
                            .padding(.vertical, 6)
                    }
                    .listRowBackground(Color.white.opacity(0.06))

                    Section {
                        if store.voyages.isEmpty {
                            Text("No entries yet. Set sail from the Harbor tab to begin your log.")
                                .foregroundStyle(.white.opacity(0.6))
                        } else {
                            ForEach(store.voyages) { voyage in
                                VoyageRow(voyage: voyage)
                            }
                            .onDelete { offsets in
                                store.deleteVoyages(at: offsets)
                            }
                        }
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
                    Text("Captain's Log")
                        .font(.system(size: 22, weight: .thin, design: .rounded))
                        .foregroundStyle(.white)
                        .fixedSize()
                }
                .sharedBackgroundVisibility(.hidden)

                if !store.voyages.isEmpty {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        EditButton()
                            .foregroundStyle(.white)
                    }
                    .sharedBackgroundVisibility(.hidden)
                }
            }
        }
    }
}

private struct StatTile: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
            Text(label)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
    }
}

private struct VoyageRow: View {
    let voyage: Voyage

    var body: some View {
        HStack {
            Image(systemName: voyage.outcome == .completed ? "checkmark.seal.fill" : "cloud.bolt.rain.fill")
                .foregroundStyle(voyage.outcome == .completed ? Color.voyageSuccess : Color.voyageDanger)
            VStack(alignment: .leading, spacing: 2) {
                Text(voyage.destinationName)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.white)
                if let intention = voyage.intention, !intention.isEmpty {
                    Text(intention)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.75))
                        .italic()
                }
                Text("\(voyage.boatName) • \(voyage.plannedMinutes) min • \(voyage.distanceNM) nm")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
            Text(voyage.date, style: .date)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.vertical, 4)
    }
}
