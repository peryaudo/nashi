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
func probe_SwiftData_Store_context_stale_append_after_removal(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("context_stale_append_after_removal", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let first = ModelContext(container)
        let second = ModelContext(container)
        first.autosaveEnabled = false
        second.autosaveEnabled = false
        let parent = Parent(1)
        let removed = Child(10)
        let kept = Child(20)
        parent.children.append(contentsOf: [removed, kept])
        first.insert(parent)
        try first.save()
        let removedID = removed.persistentModelID
        let keptID = kept.persistentModelID
        guard let held = try second.fetch(FetchDescriptor<Parent>()).first else {
            r.record("initialMissing", true)
            return
        }
        func observe(_ phase: String) {
            r.record(phase + ".memberCounts", [parent.children.count, held.children.count])
            r.record(phase + ".containsOld", [parent.children, held.children].map { rows in
                [rows.contains { $0.persistentModelID == removedID }, rows.contains { $0.persistentModelID == keptID }]
            })
            r.record(phase + ".changes", [first.hasChanges, second.hasChanges])
        }
        observe("initial")
        parent.children.removeAll { $0 === removed }
        try first.save()
        observe("firstSaved")
        let added = Child(30)
        held.children.append(added)
        observe("appended")
        r.record("heldContainsAdded", held.children.contains { $0 === added })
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
        let addedID = added.persistentModelID
        r.record("heldAddedAfterSave", [parent.children, held.children].map { $0.contains { $0.persistentModelID == addedID } })
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.code)]))
        r.record("storedParentCodes", parents.map { $0.code })
        r.record("storedMembershipCounts", parents.map { $0.children.count })
        r.record("storedMembership", parents.map { parent in
            [removedID, keptID, addedID].map { identifier in parent.children.contains { $0.persistentModelID == identifier } }
        })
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
