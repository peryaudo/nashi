// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import UIKit
import ProbeKit

@Model
private final class Row {
    var number: Int
    init(_ number: Int) { self.number = number }
}

@MainActor
private final class Journal {
    var listed: [Int]?
}

private struct Leaf: View {
    @Query private var rows: [Row]
    let journal: Journal

    init(_ journal: Journal) {
        self.journal = journal
        _rows = Query(sort: \Row.number)
    }

    var body: some View {
        journal.listed = rows.map { $0.number }
        return Color.clear
    }
}

@MainActor
private func attempt(_ r: Recorder, _ key: String, _ body: () throws -> Void) {
    do {
        try body()
        r.record(key + ".threw", false)
    } catch {
        let nsError = error as NSError
        r.record(key + ".threw", true)
        r.record(key + ".errorType", String(describing: type(of: error)))
        r.record(key + ".errorDomain", nsError.domain)
        r.record(key + ".errorCode", nsError.code)
    }
}

@MainActor
func probe_SwiftData_Store_batch_delete_query_listing(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("batch_delete_query_listing", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = container.mainContext
        context.autosaveEnabled = false
        for number in [1, 2, 3] { context.insert(Row(number)) }
        try context.save()
        let journal = Journal()
        let host = UIHostingController(rootView: Leaf(journal).modelContainer(container))
        let window = UIWindow(frame: UIScreen.main.bounds)
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        window.rootViewController = host
        window.makeKeyAndVisible()
        func settle(_ phase: String) {
            window.layoutIfNeeded()
            ProbeRunLoop.run(for: 0.04)
            window.layoutIfNeeded()
            ProbeRunLoop.run(for: 0.04)
            r.record(phase, journal.listed)
        }
        settle("initial")
        attempt(r, "call") { try context.delete(model: Row.self, where: #Predicate<Row> { $0.number >= 2 }) }
        settle("called")
        attempt(r, "save") { try context.save() }
        settle("saved")
    } catch {
        r.record("setupOrFetchError", String(describing: type(of: error)))
    }
}
