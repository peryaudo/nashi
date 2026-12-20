// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import UIKit
import ProbeKit

@Model
private final class Row {
    var label: String
    var optionalLabel: String?
    init(_ label: String, _ optionalLabel: String?) {
        self.label = label
        self.optionalLabel = optionalLabel
    }
}

@MainActor
private final class Journal {
    var values: [[String]] = []
}

private struct Leaf: View {
    @Query private var rows: [Row]
    let journal: Journal

    init(_ journal: Journal, query: Query<Row, [Row]>) {
        self.journal = journal
        _rows = query
    }

    var body: some View {
        journal.values.append(rows.map { $0.label })
        return Color.clear
    }
}

@MainActor
func probe_SwiftData_Query_string_key_path_order(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("string_key_path_order", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = container.mainContext
        context.autosaveEnabled = false
        for label in ["item 10", "B", "é", "item 2", "a"] {
            context.insert(Row(label, label))
        }
        context.insert(Row("nil value", nil))
        try context.save()

        let forward = Journal()
        let reverse = Journal()
        let optionalForward = Journal()
        let optionalReverse = Journal()
        let host = UIHostingController(rootView: Group {
            Leaf(forward, query: Query(sort: \Row.label))
            Leaf(reverse, query: Query(sort: \Row.label, order: .reverse))
            Leaf(optionalForward, query: Query(sort: \Row.optionalLabel))
            Leaf(optionalReverse, query: Query(sort: \Row.optionalLabel, order: .reverse))
        }.modelContainer(container))
        let window = UIWindow(frame: UIScreen.main.bounds)
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.04)
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.04)

        r.record("forward", forward.values)
        r.record("reverse", reverse.values)
        r.record("optionalForward", optionalForward.values)
        r.record("optionalReverse", optionalReverse.values)
        for (name, order) in [("Forward", SortOrder.forward), ("Reverse", .reverse)] {
            let descriptor = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.label, order: order)])
            let optionalDescriptor = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.optionalLabel, order: order)])
            r.record("fetch" + name, try context.fetch(descriptor).map { $0.label })
            r.record("fetchOptional" + name, try context.fetch(optionalDescriptor).map { $0.label })
        }
    } catch {
        r.record("error", true)
    }
}
