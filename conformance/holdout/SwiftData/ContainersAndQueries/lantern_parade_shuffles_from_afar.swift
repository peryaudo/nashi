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

private struct Plain: View {
    let journal: Journal
    @Query(sort: \Row.rank) private var rows: [Row]

    init(journal: Journal) { self.journal = journal }

    var body: some View {
        journal.evaluations += 1
        journal.latest["rows"] = rows.map { $0.name }
        return Color.clear
    }
}

private struct Moving: View {
    let journal: Journal
    @Query(sort: \Row.rank, animation: .default) private var rows: [Row]

    init(journal: Journal) { self.journal = journal }

    var body: some View {
        journal.evaluations += 1
        journal.latest["rows"] = rows.map { $0.name }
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
func probe_SwiftData_ContainersAndQueries_lantern_parade_shuffles_from_afar(_ r: Recorder) {
    do {
        let container = try makeContainer("lantern_parade_shuffles_from_afar")
        let context = container.mainContext
        context.insert(Row("red", 10, nil))
        context.insert(Row("blue", 20, nil))
        try context.save()
        let plain = Journal()
        let moving = Journal()
        let root = Group {
            Plain(journal: plain)
            Moving(journal: moving)
        }.modelContainer(container)
        try observe(root, [
            ("changed", {
                let other = ModelContext(container)
                other.autosaveEnabled = false
                try named("red", in: other).rank = 30
                other.insert(Row("gold", 15, nil))
                try other.save()
            }),
            ("saved", {
                try context.save()
            })
        ]) { phase in
            r.record(phase + "_plainRows", plain.latest["rows"] ?? [])
            r.record(phase + "_animatedRows", moving.latest["rows"] ?? [])
            r.record(phase + "_plainEvaluations", plain.evaluations)
            r.record(phase + "_animatedEvaluations", moving.evaluations)
        }
    } catch {
        r.record("error", true)
    }
}
