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
    var code: Int
    var parent: Parent?
    init(_ code: Int) { self.code = code }
}

@MainActor
func probe_SwiftData_Store_context_stale_append_after_move(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("context_stale_append_after_move", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let first = ModelContext(container)
        let second = ModelContext(container)
        first.autosaveEnabled = false
        second.autosaveEnabled = false
        let source = Parent(1)
        let destination = Parent(2)
        let moved = Child(10)
        let kept = Child(20)
        source.children.append(moved)
        destination.children.append(kept)
        first.insert(source)
        first.insert(destination)
        try first.save()
        let parentDescriptor = FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.code)])
        let heldParents = try second.fetch(parentDescriptor)
        guard let heldSource = heldParents.first(where: { $0.code == 1 }),
              let heldDestination = heldParents.first(where: { $0.code == 2 }) else {
            r.record("initialMissing", true)
            return
        }
        func observe(_ phase: String) {
            r.record(phase + ".firstMembership", [source, destination].map { $0.children.map { $0.code }.sorted() })
            r.record(phase + ".secondMembership", [heldSource, heldDestination].map { $0.children.map { $0.code }.sorted() })
            r.record(phase + ".changes", [first.hasChanges, second.hasChanges])
        }
        observe("initial")
        moved.parent = destination
        try first.save()
        observe("firstSaved")
        let added = Child(30)
        heldSource.children.append(added)
        observe("appended")
        do {
            try second.save()
            r.record("secondSaved", true)
        } catch {
            let nsError = error as NSError
            r.record("secondErrorType", String(describing: type(of: error)))
            r.record("secondErrorDomain", nsError.domain)
            r.record("secondErrorCode", nsError.code)
        }
        observe("afterSecondSave")
        let reader = ModelContext(container)
        let parents = try reader.fetch(parentDescriptor)
        r.record("storedParentCodes", parents.map { $0.code })
        r.record("storedMembership", parents.map { $0.children.map { $0.code }.sorted() })
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)]))
        r.record("storedChildCodes", children.map { $0.code })
        r.record("storedChildParents", children.map { $0.parent?.code })
    } catch {
        let nsError = error as NSError
        r.record("setupOrFetchErrorType", String(describing: type(of: error)))
        r.record("setupOrFetchErrorDomain", nsError.domain)
        r.record("setupOrFetchErrorCode", nsError.code)
    }
}
