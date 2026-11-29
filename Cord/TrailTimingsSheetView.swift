import SwiftUI

struct TrailTimingsSheetView: View {
    let route: Trail
    let focusedID: String?

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(route.timingPoints) { point in
                            TimingRow(point: point, isFocused: point.id == focusedID)
                                .id(point.id)

                            if point.id != route.timingPoints.last?.id {
                                Divider().padding(.leading, 56)
                            }
                        }
                    }
                }
                .onAppear {
                    guard let focusedID else { return }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        withAnimation {
                            proxy.scrollTo(focusedID, anchor: .center)
                        }
                    }
                }
            }
            .navigationTitle(L10n.t("timings.routeTitle"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct TimingRow: View {
    let point: TrailTimingPoint
    let isFocused: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 26))
                .foregroundColor(.orange)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(point.title)
                    .font(.subheadline.bold())

                if !point.timingText.isEmpty {
                    Text(point.timingText)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(isFocused ? Color.orange.opacity(0.12) : Color.clear)
    }
}
