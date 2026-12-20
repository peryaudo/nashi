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
    var parent: Parent?
    init(_ number: Int, parent: Parent?) {
        self.parent = parent
        self.number = number
    }
}

@MainActor
func probe_SwiftData_Store_relationship_initializer_one_early(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("relationship_initializer_one_early", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let parent = Parent("parent")
        let child = Child(9, parent: parent)
        func observe(_ phase: String) {
            r.record(phase + ".members", parent.children.map { $0.number }.sorted())
            r.record(phase + ".inverse", child.parent === parent)
            r.record(phase + ".attached", [parent.modelContext === context, child.modelContext === context])
        }
        observe("before")
        context.insert(child)
        observe("inserted")
        try context.save()
        observe("saved")
        r.record("counts", [try context.fetchCount(FetchDescriptor<Parent>()), try context.fetchCount(FetchDescriptor<Child>())])
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
