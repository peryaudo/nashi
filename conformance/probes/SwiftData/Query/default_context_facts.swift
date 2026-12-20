// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import UIKit
import ProbeKit

@Model
private final class Row {
    var label: String = ""
    init() {}
}

@MainActor
private final class Journal {
    var identity: [[Bool]] = []
    var environmentEntities: [[String]] = []
    var queryEntities: [[String]] = []
    var autosave: [[Bool]] = []
    var errorIsNil: [Bool] = []
    var counts: [Int] = []
}

private struct Leaf: View {
    @Environment(\.modelContext) private var context
    @Query private var rows: [Row]
    let journal: Journal

    var body: some View {
        let environmentContext = context
        let queryContext = _rows.modelContext
        journal.identity.append([
            environmentContext === queryContext,
            environmentContext === context,
            queryContext === _rows.modelContext
        ])
        journal.environmentEntities.append(environmentContext.container.schema.entities.map { $0.name }.sorted())
        journal.queryEntities.append(queryContext.container.schema.entities.map { $0.name }.sorted())
        journal.autosave.append([environmentContext.autosaveEnabled, queryContext.autosaveEnabled])
        journal.errorIsNil.append(_rows.fetchError == nil)
        journal.counts.append(rows.count)
        return Color.clear
    }
}

@MainActor
func probe_SwiftData_Query_default_context_facts(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Leaf(journal: journal))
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
    r.record("identity", journal.identity)
    r.record("environmentEntities", journal.environmentEntities)
    r.record("queryEntities", journal.queryEntities)
    r.record("autosave", journal.autosave)
    r.record("fetchErrorIsNil", journal.errorIsNil)
    r.record("counts", journal.counts)
}
