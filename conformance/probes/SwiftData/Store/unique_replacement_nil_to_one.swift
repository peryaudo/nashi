// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var label: String
    @Relationship(inverse: \Child.parent) var children: [Child] = []
    init(_ label: String) { self.label = label }
}

@Model
private final class Child {
    @Attribute(.unique) var code: Int
    var parent: Parent?
    init(_ code: Int) { self.code = code }
}

@MainActor
func probe_SwiftData_Store_unique_replacement_nil_to_one(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("unique_replacement_nil_to_one", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let parent = Parent("stored parent")
        let original = Child(1)
        original.parent = parent
        context.insert(original)
        try context.save()
        let identifier = original.persistentModelID
        let incoming = Child(1)
        context.insert(incoming)
        try context.save()
        r.record("heldParent", [original.parent === parent, incoming.parent === parent])
        r.record("heldNil", [original.parent == nil, incoming.parent == nil])
        r.record("heldMembers", [parent.children.count, parent.children.filter { $0 === original }.count, parent.children.filter { $0 === incoming }.count])
        let reader = ModelContext(container)
        let children = try reader.fetch(FetchDescriptor<Child>())
        r.record("storedParent", children.map { $0.parent?.label })
        r.record("storedIdentity", children.map { $0.persistentModelID == identifier })
        let parents = try reader.fetch(FetchDescriptor<Parent>())
        r.record("storedMembers", parents.map { $0.children.map { $0.code }.sorted() })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
