// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var score: Int
    @Relationship(inverse: \Child.parent) var children: [Child] = []
    init(_ score: Int) { self.score = score }
}

@Model
private final class Child {
    var code: Int
    var parent: Parent?
    init(_ code: Int, parent: Parent?) {
        self.code = code
        self.parent = parent
    }
}

@MainActor
func probe_SwiftData_Store_sort_optional_related_pending(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("sort_optional_related_pending", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let low = Parent(1)
        let high = Parent(9)
        let first = Child(20, parent: low)
        let second = Child(10, parent: high)
        context.insert(first)
        context.insert(second)
        try context.save()
        var descriptor = FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.parent?.score), SortDescriptor(\Child.code)])
        func fetch(_ phase: String) {
            do {
                let rows = try context.fetch(descriptor)
                r.record(phase + ".codes", rows.map { $0.code })
                r.record(phase + ".scores", rows.map { $0.parent?.score })
                r.record(phase + ".childIdentity", rows.map { [$0 === first, $0 === second] })
                r.record(phase + ".parentIdentity", rows.map { [$0.parent === low, $0.parent === high] })
            } catch {
                let nsError = error as NSError
                r.record(phase + ".errorType", String(describing: type(of: error)))
                r.record(phase + ".errorDomain", nsError.domain)
                r.record(phase + ".errorCode", nsError.code)
            }
            r.record(phase + ".heldScores", [low.score, high.score])
            r.record(phase + ".pending", [low.hasChanges, high.hasChanges, context.hasChanges])
        }
        fetch("saved")
        low.score = 12
        high.score = 0
        descriptor.includePendingChanges = true
        fetch("including")
        descriptor.includePendingChanges = false
        fetch("excluding")
    } catch {
        r.record("setupError", String(describing: type(of: error)))
    }
}
