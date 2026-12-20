// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import UIKit
import ProbeKit

@Model
private final class Row {
    var name: String
    var rank: Int
    var note: String?
    init(_ name: String, _ rank: Int, _ note: String? = nil) {
        self.name = name
        self.rank = rank
        self.note = note
    }
}

@Model
private final class Other {
    var number: Int = 0
    init() {}
}

@MainActor
private final class Journal {
    var values: [[String]] = []
    var contexts: [[Bool]] = []
    var expected: ModelContainer?
    var held: Row?
    var identity: [Bool] = []
    var change: ((Int) -> Void)?
}

private struct Leaf: View {
    @Environment(\.modelContext) private var context
    @Query private var rows: [Row]
    let journal: Journal
    let unordered: Bool
    let countOnly: Bool
    let readNote: Bool
    init(_ journal: Journal, query: Query<Row, [Row]> = Query(), unordered: Bool = false,
         countOnly: Bool = false, readNote: Bool = false) {
        self.journal = journal
        self._rows = query
        self.unordered = unordered
        self.countOnly = countOnly
        self.readNote = readNote
    }
    var body: some View {
        let values = countOnly ? [String(rows.count)] : rows.map {
            readNote ? $0.name + ":" + ($0.note ?? "") : $0.name
        }
        journal.values.append(unordered ? values.sorted() : values)
        if let expected = journal.expected {
            journal.contexts.append([
                context === expected.mainContext,
                _rows.modelContext === expected.mainContext,
                context.container === expected,
                _rows.modelContext.container === expected,
                context.autosaveEnabled,
                _rows.fetchError == nil
            ])
        }
        if let held = journal.held {
            journal.identity.append(rows.contains { $0 === held })
        }
        return Color.clear
    }
}

@MainActor
private func container(_ name: String) throws -> ModelContainer {
    let schema = Schema([Row.self, Other.self])
    let config = ModelConfiguration(name, schema: schema, isStoredInMemoryOnly: true)
    let result = try ModelContainer(for: schema, configurations: [config])
    result.mainContext.autosaveEnabled = false
    return result
}

@MainActor
private func observe<V: View>(_ root: V, _ journals: [Journal], _ r: Recorder,
                             steps: [() throws -> Void] = []) throws {
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        for journal in journals { journal.change = nil }
    }
    func capture(_ phase: String) {
        for (index, journal) in journals.enumerated() {
            let key = phase + "_" + String(index)
            r.record(key + "_count", journal.values.count)
            r.record(key + "_values", journal.values)
        }
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    capture("firstLayout")
    ProbeRunLoop.run(for: 0.04)
    capture("initial")
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.04)
    capture("initialRest")
    for (index, step) in steps.enumerated() {
        let phase = "step" + String(index)
        try step()
        capture(phase + "Written")
        ProbeRunLoop.run(for: 0.04)
        capture(phase + "Turns")
        window.layoutIfNeeded()
        capture(phase + "Layout")
        ProbeRunLoop.run(for: 0.04)
        capture(phase + "Rest")
    }
}

private struct Parent: View {
    let journal: Journal
    @State private var setting = 2
    @State private var order = false
    @State private var unrelated = 0
    @State private var visible = true
    let kind: String
    var body: some View {
        journal.change = { value in
            switch kind {
            case "filter": setting = value
            case "order": order = value != 0
            case "unrelated": unrelated = value
            default: visible = value != 0
            }
        }
        let threshold = setting
        let query = Query<Row, [Row]>(filter: #Predicate<Row> { $0.rank == threshold }, sort: \Row.rank, order: order ? .reverse : .forward)
        return Group {
            if visible {
                Leaf(journal, query: query)
            }
            if unrelated == 1 { Color.clear }
        }
    }
}

@MainActor
func probe_SwiftData_Query_rebuild_membership(_ r: Recorder) {
    do {
        let c = try container("rebuild_membership")
        let context = c.mainContext
        let journal = Journal()
        for (name, rank) in [("C", 3), ("A", 1), ("B", 2)] { context.insert(Row(name, rank)) }
        try context.save()
        try observe(Parent(journal: journal, kind: "filter").modelContainer(c), [journal], r, steps: [{ journal.change?(3) }, { context.insert(Row("newOnly", 3)) }, { context.insert(Row("oldOnly", 2)) }])
    } catch {
        r.record("error", true)
    }
}
