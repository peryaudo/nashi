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
func probe_SwiftData_Store_predicate_to_many_excluding_pending(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("predicate_to_many_excluding_pending", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let entering = Parent(10)
        let leaving = Parent(20)
        let first = Child(1)
        let second = Child(2)
        entering.children.append(first)
        leaving.children.append(second)
        context.insert(entering)
        context.insert(leaving)
        try context.save()
        first.score = 2
        second.score = 1
        let predicate = #Predicate<Parent> { parent in parent.children.contains { $0.score == 2 } }
        var descriptor = FetchDescriptor<Parent>(predicate: predicate, sortBy: [SortDescriptor(\Parent.code)])
        func state(_ phase: String) {
            r.record(phase + ".scores", [first.score, second.score])
            r.record(phase + ".changed", [first.hasChanges, second.hasChanges, context.hasChanges])
        }
        state("before")
        for pending in [true, false] {
            descriptor.includePendingChanges = pending
            let key = String(pending)
            do {
                let rows = try context.fetch(descriptor)
                r.record(key + ".codes", rows.map { $0.code })
                r.record(key + ".relatedValues", rows.map { $0.children.map { $0.score }.sorted() })
                r.record(key + ".parentIdentity", rows.map { [$0 === entering, $0 === leaving] })
                r.record(key + ".childIdentity", rows.map { row in [row.children.contains { $0 === first }, row.children.contains { $0 === second }] })
            } catch {
                let nsError = error as NSError
                r.record(key + ".errorType", String(describing: type(of: error)))
                r.record(key + ".errorDomain", nsError.domain)
                r.record(key + ".errorCode", nsError.code)
            }
            state(key + ".after")
        }
    } catch {
        r.record("setupError", String(describing: type(of: error)))
    }
}
