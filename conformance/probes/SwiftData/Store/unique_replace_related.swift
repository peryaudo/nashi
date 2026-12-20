// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    @Attribute(.unique) var code: Int
    var label: String
    @Relationship(inverse: \Child.parent) var children: [Child] = []
    init(_ code: Int, _ label: String) { self.code = code; self.label = label }
}

@Model
private final class Child {
    var number: Int
    var parent: Parent?
    init(_ number: Int) { self.number = number }
}

@MainActor
func probe_SwiftData_Store_unique_replace_related(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("unique_replace_related", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let old = Parent(1, "old")
        let oldChild = Child(10)
        old.children.append(oldChild)
        context.insert(old)
        try context.save()
        let incoming = Parent(1, "new")
        let newChild = Child(20)
        incoming.children.append(newChild)
        context.insert(incoming)
        try context.save()
        let parents = try context.fetch(FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.label)]))
        r.record("parents", parents.map { $0.label })
        r.record("parentMembers", parents.map { $0.children.map { $0.number }.sorted() })
        r.record("parentIdentity", parents.map { [$0 === old, $0 === incoming] })
        r.record("heldMembers", [old.children.map { $0.number }.sorted(), incoming.children.map { $0.number }.sorted()])
        r.record("heldChildInverse", [oldChild, newChild].map { [$0.parent === old, $0.parent === incoming, $0.parent == nil] })
        let reader = ModelContext(container)
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.number)]))
        r.record("storedChildren", children.map { $0.number })
        for child in children { r.record("parentOf" + String(child.number), child.parent?.label) }
        let stored = try reader.fetch(FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.label)]))
        r.record("storedMembers", stored.map { $0.children.map { $0.number }.sorted() })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
