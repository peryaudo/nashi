// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import UIKit
import ProbeKit

@Model
private final class Row {
    var name: String
    init(_ name: String) { self.name = name }
}

@ModelActor
private actor Writer {
    func insert() throws {
        modelContext.insert(Row("jar"))
        modelContext.insert(Row("urn"))
        modelContext.insert(Row("vat"))
        try modelContext.save()
    }
}

@MainActor
private final class Journal {
    var events: [String] = []
    var failed = false
    var finished = false
}

private struct Screen: View {
    let journal: Journal
    let container: ModelContainer
    @Query(sort: \Row.name) var rows: [Row]
    @State var loaded = false

    var body: some View {
        journal.events.append("body:" + String(loaded) + ":" + String(rows.count))
        return Color.clear
            .task { await load() }
    }

    private func load() async {
        let container = container
        let writer = await Task.detached { Writer(modelContainer: container) }.value
        do { try await writer.insert() } catch { journal.failed = true }
        loaded = true
        journal.finished = true
    }
}

@MainActor
func probe_SwiftData_Query_distant_courier_counts_parcels(_ r: Recorder) {
    let journal = Journal()
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("distant_courier_counts_parcels", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let host = UIHostingController(rootView: Screen(journal: journal, container: container)
            .modelContainer(container))
        let window = UIWindow(frame: UIScreen.main.bounds)
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        let finished = ProbeRunLoop.run(until: { journal.finished }, timeout: 0.4)
        ProbeRunLoop.run(for: 0.1)
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.1)
        r.record("finished", finished)
        r.record("failed", journal.failed)
        r.record("events", journal.events)
    } catch {
        r.record("error", true)
    }
}
