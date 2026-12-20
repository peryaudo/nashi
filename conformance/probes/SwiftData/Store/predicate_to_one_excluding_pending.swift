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
func probe_SwiftData_Store_predicate_to_one_excluding_pending(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("predicate_to_one_excluding_pending", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let entering = Parent(1)
        let leaving = Parent(2)
        let first = Child(10)
        let second = Child(20)
        entering.children.append(first)
        leaving.children.append(second)
        context.insert(entering)
        context.insert(leaving)
        try context.save()
        entering.score = 2
        leaving.score = 1
        let predicate = #Predicate<Child> { child in child.parent?.score == 2 }
        var descriptor = FetchDescriptor<Child>(predicate: predicate, sortBy: [SortDescriptor(\Child.code)])
        func state(_ phase: String) {
            r.record(phase + ".scores", [entering.score, leaving.score])
            r.record(phase + ".changed", [entering.hasChanges, leaving.hasChanges, context.hasChanges])
        }
        state("before")
        for pending in [true, false] {
            descriptor.includePendingChanges = pending
            let key = String(pending)
            do {
                let rows = try context.fetch(descriptor)
                r.record(key + ".codes", rows.map { $0.code })
                r.record(key + ".relatedValues", rows.map { $0.parent?.score })
                r.record(key + ".childIdentity", rows.map { [$0 === first, $0 === second] })
                r.record(key + ".parentIdentity", rows.map { [$0.parent === entering, $0.parent === leaving] })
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
