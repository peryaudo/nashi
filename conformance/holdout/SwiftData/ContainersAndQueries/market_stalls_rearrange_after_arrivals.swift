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
    var score: Int?
    init(_ name: String, _ rank: Int, _ score: Int?) {
        self.name = name
        self.rank = rank
        self.score = score
    }
}

@MainActor
private final class Journal {
    var latest: [String: [String]] = [:]
    var evaluations = 0
}

private struct Leaf: View {
    let journal: Journal
    @Query(filter: #Predicate<Row> { $0.rank >= 3 }, sort: [SortDescriptor(\Row.rank)]) private var arrayForward: [Row]
    @Query(sort: \Row.rank, order: .reverse) private var keyReverse: [Row]
    @Query(sort: \Row.score) private var optionalForward: [Row]
    @Query(sort: \Row.score, order: .reverse) private var optionalReverse: [Row]
    @Query(sort: [SortDescriptor(\Row.score, order: .reverse)]) private var optionalArray: [Row]
    @Query(filter: #Predicate<Row> { $0.rank >= 3 }) private var filterOnly: [Row]

    init(journal: Journal) { self.journal = journal }

    var body: some View {
        journal.evaluations += 1
        journal.latest["arrayForward"] = arrayForward.map { $0.name }
        journal.latest["keyReverse"] = keyReverse.map { $0.name }
        journal.latest["optionalForward"] = optionalForward.map { $0.name }
        journal.latest["optionalReverse"] = optionalReverse.map { $0.name }
        journal.latest["optionalArray"] = optionalArray.map { $0.name }
        journal.latest["filterOnly"] = filterOnly.map { $0.name }.sorted()
        return Color.clear
    }
}

@MainActor
private func makeContainer(_ label: String) throws -> ModelContainer {
    let schema = Schema([Row.self])
    let configuration = ModelConfiguration(label, schema: schema, isStoredInMemoryOnly: true)
    let container = try ModelContainer(for: schema, configurations: [configuration])
    container.mainContext.autosaveEnabled = false
    return container
}

@MainActor
private func named(_ name: String, in context: ModelContext) throws -> Row {
    try context.fetch(FetchDescriptor<Row>()).first { $0.name == name }!
}

@MainActor
private func observe<V: View>(_ root: V, _ steps: [(String, () throws -> Void)],
                             _ capture: (String) -> Void) throws {
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    func settle() {
        ProbeRunLoop.run(for: 0.04)
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.04)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    settle()
    capture("initial")
    for (phase, step) in steps {
        try step()
        settle()
        capture(phase)
    }
}

@MainActor
func probe_SwiftData_ContainersAndQueries_market_stalls_rearrange_after_arrivals(_ r: Recorder) {
    do {
        let container = try makeContainer("market_stalls_rearrange_after_arrivals")
        let context = container.mainContext
        context.insert(Row("plum", 8, nil))
        context.insert(Row("fig", 2, 41))
        context.insert(Row("kiwi", 5, 77))
        context.insert(Row("date", 3, 12))
        try context.save()
        let journal = Journal()

        try observe(Leaf(journal: journal).modelContainer(container), [
            ("inserted", {
                context.insert(Row("pear", 1, 99))
                context.insert(Row("lime", 6, 3))
            }),
            ("deleted", {
                context.delete(try named("kiwi", in: context))
            }),
            ("saved", {
                try context.save()
            })
        ]) { phase in
            for key in journal.latest.keys.sorted() {
                r.record(phase + "_" + key, journal.latest[key]!)
            }
        }
    } catch {
        r.record("error", true)
    }
}
