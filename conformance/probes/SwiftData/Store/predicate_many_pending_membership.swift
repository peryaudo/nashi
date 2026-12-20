// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var code: Int
    @Relationship(inverse: \Child.parent) var children: [Child] = []
    init(_ code: Int) { self.code = code }
}

@Model
private final class Child {
    var score: Int
    var parent: Parent?
    init(_ score: Int) { self.score = score }
}

@MainActor
func probe_SwiftData_Store_predicate_many_pending_membership(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("predicate_many_pending_membership", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let entering = Parent(10)
        let leaving = Parent(20)
        let moved = Child(2)
        let nonmatching = Child(1)
        entering.children.append(nonmatching)
        leaving.children.append(moved)
        context.insert(entering)
        context.insert(leaving)
        try context.save()
        let predicate = #Predicate<Parent> { parent in parent.children.contains { $0.score == 2 } }
        var descriptor = FetchDescriptor<Parent>(predicate: predicate, sortBy: [SortDescriptor(\Parent.code)])
        func fetch(_ phase: String) {
            do {
                let rows = try context.fetch(descriptor)
                r.record(phase + ".codes", rows.map { $0.code })
                r.record(phase + ".relatedScores", rows.map { $0.children.map { $0.score }.sorted() })
                r.record(phase + ".rootIdentity", rows.map { [$0 === entering, $0 === leaving] })
            } catch {
                let nsError = error as NSError
                r.record(phase + ".errorType", String(describing: type(of: error)))
                r.record(phase + ".errorDomain", nsError.domain)
                r.record(phase + ".errorCode", nsError.code)
            }
            r.record(phase + ".heldMembership", [entering.children.map { $0.score }.sorted(), leaving.children.map { $0.score }.sorted()])
            r.record(phase + ".heldInverse", [moved.parent === entering, moved.parent === leaving, moved.parent == nil])
            r.record(phase + ".pending", [entering.hasChanges, leaving.hasChanges, moved.hasChanges, context.hasChanges])
        }
        fetch("saved")
        leaving.children.removeAll()
        entering.children.append(moved)
        descriptor.includePendingChanges = true
        fetch("including")
        descriptor.includePendingChanges = false
        fetch("excluding")
    } catch {
        r.record("setupError", String(describing: type(of: error)))
    }
}
