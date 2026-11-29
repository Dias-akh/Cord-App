import SwiftUI

struct TrailTimingsView: View {
    let route: Trail
    let focusedPointId: String?
    let loadTiming: (TrailTimingPoint) -> String
    let saveTiming: (String, TrailTimingPoint) -> Void

    @State private var texts: [String: String] = [:]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollViewReader { proxy in
                List {
                    if route.timingPoints.isEmpty {
                        Text(L10n.t("timings.noPoints"))
                            .foregroundColor(.secondary)
                    }

                    ForEach(route.timingPoints) { point in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(point.title)
                                .font(.subheadline.bold())
                            TextField(L10n.t("timings.placeholder"), text: bindingFor(point))
                                .textFieldStyle(.roundedBorder)
                        }
                        .padding(.vertical, 4)
                        .id(point.id)
                        .listRowBackground(
                            focusedPointId == point.id
                            ? Color.accentColor.opacity(0.15)
                            : Color.clear
                        )
                    }
                }
                .listStyle(.insetGrouped)
                .onAppear {
                    for point in route.timingPoints {
                        texts[point.id] = loadTiming(point)
                    }
                    if let focusedPointId {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            withAnimation {
                                proxy.scrollTo(focusedPointId, anchor: .top)
                            }
                        }
                    }
                }
            }
            .navigationTitle(route.localizedName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(L10n.t("common.done")) { dismiss() }
                        .bold()
                }
            }
        }
    }

    private func bindingFor(_ point: TrailTimingPoint) -> Binding<String> {
        Binding(
            get: { texts[point.id] ?? "" },
            set: { newValue in
                texts[point.id] = newValue
                saveTiming(newValue, point)
            }
        )
    }
}
