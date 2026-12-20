// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import UIKit
import ProbeKit

@Model
private final class Row {
    var label: String
    var rank: Int
    var optionalRank: Int?
    init(_ label: String, _ rank: Int) {
        self.label = label
        self.rank = rank
        self.optionalRank = rank
    }
}

@MainActor
private final class Journal {
    var membership: [String]?
}

private struct Leaf: View {
    @Query private var rows: [Row]
    let journal: Journal

    init(_ journal: Journal, query: Query<Row, [Row]>) {
        self.journal = journal
        _rows = query
    }

    var body: some View {
        journal.membership = rows.map { $0.label }.sorted()
        return Color.clear
    }
}

@MainActor
func probe_SwiftData_Query_saved_pending_membership(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("saved_pending_membership", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = container.mainContext
        context.autosaveEnabled = false
        context.insert(Row("saved", 5))
        try context.save()
        context.insert(Row("pending", 5))

        let forward = Journal()
        let reverse = Journal()
        let optionalForward = Journal()
        let optionalReverse = Journal()
        let descriptorForward = Journal()
        let descriptorReverse = Journal()
        let host = UIHostingController(rootView: Group {
            Leaf(forward, query: Query(sort: \Row.rank))
            Leaf(reverse, query: Query(sort: \Row.rank, order: .reverse))
            Leaf(optionalForward, query: Query(sort: \Row.optionalRank))
            Leaf(optionalReverse, query: Query(sort: \Row.optionalRank, order: .reverse))
            Leaf(descriptorForward, query: Query(sort: [SortDescriptor(\Row.rank)]))
            Leaf(descriptorReverse, query: Query(sort: [SortDescriptor(\Row.rank, order: .reverse)]))
        }.modelContainer(container))
        let window = UIWindow(frame: UIScreen.main.bounds)
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        func capture(_ phase: String) throws {
            r.record(phase + "Forward", forward.membership)
            r.record(phase + "Reverse", reverse.membership)
            r.record(phase + "OptionalForward", optionalForward.membership)
            r.record(phase + "OptionalReverse", optionalReverse.membership)
            r.record(phase + "DescriptorForward", descriptorForward.membership)
            r.record(phase + "DescriptorReverse", descriptorReverse.membership)
            r.record(phase + "FetchForward", try context.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.rank)])).map { $0.label }.sorted())
            r.record(phase + "FetchReverse", try context.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.rank, order: .reverse)])).map { $0.label }.sorted())
        }
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.04)
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.04)
        try capture("beforeSave")

        try context.save()
        ProbeRunLoop.run(for: 0.04)
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.04)
        try capture("settled")
    } catch {
        r.record("error", true)
    }
}
