import Foundation
import SwiftUI

struct PerformanceRecord: Identifiable {
    let id: Int
    let title: String
    let date: Date
    let score: Int
}

// MARK: - Baseline (Unoptimized) Workload vs. Improved Workload

enum WorkloadSimulator {
    static func makeSampleDataset(count: Int = 2000) -> [PerformanceRecord] {
        let baseDate = Date(timeIntervalSince1970: 1_764_600_000)
        return (0..<count).map { index in
            PerformanceRecord(
                id: index,
                title: "Submission #\(index)",
                date: baseDate.addingTimeInterval(TimeInterval(index * 3600)),
                score: (index * 17) % 101
            )
        }
    }

    /// Baseline issue: Allocates a brand-new DateFormatter (expensive ICU setup) for every row.
    static func formatDateUncached(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    /// Targeted improvement: Reuse a single cached DateFormatter instance across all rows.
    private static let cachedFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()

    static func formatDateCached(_ date: Date) -> String {
        cachedFormatter.string(from: date)
    }
}

struct PerformanceComparisonView: View {
    @State private var records = WorkloadSimulator.makeSampleDataset()
    @State private var useOptimizedMode: Bool = false
    @State private var searchText: String = ""
    @State private var cachedFiltered: [PerformanceRecord] = []

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Toggle("Use Cached Formatter & Pre-Filtered List", isOn: $useOptimizedMode)
                    .padding(.horizontal)

                List(useOptimizedMode ? cachedFiltered : unoptimizedFiltered()) { record in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(record.title).font(.headline)
                            Text(
                                useOptimizedMode
                                    ? WorkloadSimulator.formatDateCached(record.date)
                                    : WorkloadSimulator.formatDateUncached(record.date)
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(record.score)%")
                            .monospacedDigit()
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Filter submissions")
            .navigationTitle("Lab 11: Profiling")
            .onAppear { recomputeFiltered() }
            .onChange(of: searchText) { _, _ in recomputeFiltered() }
        }
    }

    /// Baseline: Re-sorts and filters the entire 2000-item array inside body evaluation.
    private func unoptimizedFiltered() -> [PerformanceRecord] {
        records
            .filter { searchText.isEmpty || $0.title.localizedCaseInsensitiveContains(searchText) }
            .sorted { $0.score > $1.score }
    }

    /// Improved: Recomputes filtered/sorted slice only when `searchText` changes.
    private func recomputeFiltered() {
        cachedFiltered = unoptimizedFiltered()
    }
}
