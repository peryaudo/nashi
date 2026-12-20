// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var name: String
    @Relationship(inverse: \Child.parent) var children: [Child] = []
    init(_ name: String) { self.name = name }
}

@Model
private final class Child {
    var code: Int
    var parent: Parent
    init(_ code: Int, parent: Parent) {
        self.code = code
        self.parent = parent
    }
}

@MainActor
func probe_SwiftData_Store_context_sequential_required_child_insert_delete(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("context_sequential_required_child_insert_delete", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let first = ModelContext(container)
        let second = ModelContext(container)
        first.autosaveEnabled = false
        second.autosaveEnabled = false
        let held = Parent("original")
        let existing = Child(5, parent: held)
        first.insert(existing)
        try first.save()
        let identifier = held.persistentModelID
        guard let copy = try second.fetch(FetchDescriptor<Parent>()).first else {
            r.record("initialMissing", true)
            return
        }
        copy.name = "updated"
        try second.save()
        r.record("secondName", copy.name)
        r.record("secondChanged", second.hasChanges)
        func observe(_ phase: String) {
            r.record(phase + ".name", held.name)
            r.record(phase + ".parentChanged", held.hasChanges)
            r.record(phase + ".parentListed", first.changedModelsArray.contains { $0 === held })
            r.record(phase + ".members", held.children.map { $0.code }.sorted())
        }
        observe("beforeInsert")
        let child = Child(10, parent: held)
        first.insert(child)
        first.delete(existing)
        observe("beforeSave")
        r.record("heldInverseBeforeSave", child.parent === held)
        do {
            try first.save()
            r.record("saved", true)
        } catch {
            r.record("saveErrorDomain", (error as NSError).domain)
            r.record("saveErrorCode", (error as NSError).code)
        }
        observe("afterSave")
        r.record("heldInverseAfterSave", child.parent === held)
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.name)]))
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)]))
        r.record("storedNames", parents.map { $0.name })
        r.record("storedParentIdentifiers", parents.map { $0.persistentModelID == identifier })
        r.record("storedMembership", parents.map { $0.children.map { $0.code }.sorted() })
        r.record("storedChildCodes", children.map { $0.code })
        r.record("storedChildParentNames", children.map { $0.parent.name })
        r.record("storedChildParentIdentifiers", children.map { $0.parent.persistentModelID == identifier })
        r.record("storedInverse", children.map { child in parents.contains { $0 === child.parent } })
    } catch {
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", (error as NSError).domain)
        r.record("errorCode", (error as NSError).code)
    }
}
