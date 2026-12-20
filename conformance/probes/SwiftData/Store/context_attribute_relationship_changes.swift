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
    var number: Int
    init(_ number: Int) { self.number = number }
    var parent: Parent?
}

@MainActor
func probe_SwiftData_Store_context_attribute_relationship_changes(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("context_attribute_relationship_changes", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let first = ModelContext(container)
        let second = ModelContext(container)
        first.autosaveEnabled = false
        second.autosaveEnabled = false
        let original = Parent("original")
        let initial = Child(1)
        original.children.append(initial)
        first.insert(original)
        try first.save()
        guard let held = try second.fetch(FetchDescriptor<Parent>()).first else {
            r.record("initialMissing", true)
            return
        }
        r.record("initialMembers", held.children.map { $0.number }.sorted())
        original.name = "updated"
        let added = Child(2)
        held.children.append(added)
        try second.save()
        do {
            try first.save()
            r.record("saved", true)
        } catch {
            let nsError = error as NSError
            r.record("errorType", String(describing: type(of: error)))
            r.record("errorDomain", nsError.domain)
            r.record("errorCode", nsError.code)
        }
        r.record("heldNames", [original.name, held.name])
        r.record("heldMembers", [original.children.map { $0.number }.sorted(), held.children.map { $0.number }.sorted()])
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.name)]))
        r.record("storedNames", parents.map { $0.name })
        r.record("storedMembers", parents.map { $0.children.map { $0.number }.sorted() })
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.number)]))
        r.record("storedChildren", children.map { $0.number })
        for child in children { r.record("parentOf" + String(child.number), child.parent?.name) }
    } catch {
        r.record("setupOrFetchError", String(describing: type(of: error)))
    }
}
