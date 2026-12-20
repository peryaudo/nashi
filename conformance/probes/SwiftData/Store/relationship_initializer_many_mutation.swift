// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var name: String
    @Relationship(inverse: \Child.parent) var children: [Child]
    init(_ name: String, children: [Child]) {
        self.name = name
        self.children = children
    }
}

@Model
private final class Child {
    var number: Int
    var parent: Parent?
    init(_ number: Int) { self.number = number }
}

@MainActor
func probe_SwiftData_Store_relationship_initializer_many_mutation(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("relationship_initializer_many_mutation", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let first = Child(4)
        let second = Child(7)
        let third = Child(12)
        let parent = Parent("parent", children: [first, second])
        func observe(_ phase: String) {
            r.record(phase + ".members", parent.children.map { $0.number }.sorted())
            r.record(phase + ".inverse", [first.parent === parent, second.parent === parent, third.parent === parent])
            r.record(phase + ".attached", [parent.modelContext === context, first.modelContext === context, second.modelContext === context, third.modelContext === context])
        }
        observe("beforeMutation")
        parent.children.removeFirst()
        parent.children.append(third)
        observe("afterMutation")
        context.insert(parent)
        observe("inserted")
        try context.save()
        observe("saved")
        r.record("counts", [try context.fetchCount(FetchDescriptor<Parent>()), try context.fetchCount(FetchDescriptor<Child>())])
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
