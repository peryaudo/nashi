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
    init(_ name: String, _ rank: Int) {
        self.name = name
        self.rank = rank
    }
}

@MainActor
private final class Journal {
    var membership: [String]?
}

private struct Leaf: View {
    @Query private var rows: [Row]
    let journal: Journal

    init(_ journal: Journal) {
        self.journal = journal
    }

    var body: some View {
        journal.membership = rows.map { $0.name }.sorted()
        return Color.clear
    }
}

@MainActor
func probe_SwiftData_Query_unordered_membership(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("unordered_membership", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = container.mainContext
        context.autosaveEnabled = false
        for n in [3, 1, 2] { context.insert(Row(String(n), n)) }
        let journal = Journal()
        let host = UIHostingController(rootView: Leaf(journal).modelContainer(container))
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
        r.record("beforeSave", journal.membership)

        try context.save()
        ProbeRunLoop.run(for: 0.04)
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.04)
        r.record("settled", journal.membership)
    } catch {
        r.record("error", true)
    }
}
