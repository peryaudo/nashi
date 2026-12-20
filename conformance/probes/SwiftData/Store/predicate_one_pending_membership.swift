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
    init(_ code: Int) { self.code = code }
}

@MainActor
func probe_SwiftData_Store_predicate_one_pending_membership(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("predicate_one_pending_membership", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let parent = Parent(2)
        let entering = Child(10)
        let leaving = Child(20)
        leaving.parent = parent
        context.insert(parent)
        context.insert(entering)
        try context.save()
        let predicate = #Predicate<Child> { child in child.parent?.score == 2 }
        var descriptor = FetchDescriptor<Child>(predicate: predicate, sortBy: [SortDescriptor(\Child.code)])
        func fetch(_ phase: String) {
            do {
                let rows = try context.fetch(descriptor)
                r.record(phase + ".codes", rows.map { $0.code })
                r.record(phase + ".relatedScores", rows.map { $0.parent?.score })
                r.record(phase + ".rootIdentity", rows.map { [$0 === entering, $0 === leaving] })
            } catch {
                let nsError = error as NSError
                r.record(phase + ".errorType", String(describing: type(of: error)))
                r.record(phase + ".errorDomain", nsError.domain)
                r.record(phase + ".errorCode", nsError.code)
            }
            r.record(phase + ".heldInverse", [entering.parent === parent, leaving.parent === parent])
            r.record(phase + ".heldMembership", parent.children.map { $0.code }.sorted())
            r.record(phase + ".pending", [entering.hasChanges, leaving.hasChanges, parent.hasChanges, context.hasChanges])
        }
        fetch("saved")
        leaving.parent = nil
        entering.parent = parent
        descriptor.includePendingChanges = true
        fetch("including")
        descriptor.includePendingChanges = false
        fetch("excluding")
    } catch {
        r.record("setupError", String(describing: type(of: error)))
    }
}
