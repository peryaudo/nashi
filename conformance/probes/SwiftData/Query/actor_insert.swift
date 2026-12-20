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

@ModelActor
private actor Writer {
    func insert() throws {
        modelContext.insert(Row("actor", 3))
        try modelContext.save()
    }
}

@MainActor
func probe_SwiftData_Query_actor_insert(_ r: Recorder) {
    do {
        let c = try container("actor_insert")
        let context = c.mainContext
        let journal = Journal()
        try observe(Leaf(journal, query: Query(filter: #Predicate<Row> { $0.rank >= 2 }, sort: \Row.rank)).modelContainer(c), [journal], r, steps: [
            {
                var complete = false
                let worker = Writer(modelContainer: c)
                let task = Task { @MainActor in
                    do { try await worker.insert() } catch { r.record("actorError", true) }
                    complete = true
                }
                let finished = ProbeRunLoop.run(until: { complete }, timeout: 0.3)
                if !finished { task.cancel() }
                r.record("actorFinished", finished)
            }
        ])
    } catch {
        r.record("error", true)
    }
}
