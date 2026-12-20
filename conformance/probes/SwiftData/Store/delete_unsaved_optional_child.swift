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
    var parent: Parent?
    init(_ code: Int, parent: Parent?) {
        self.code = code
        self.parent = parent
    }
}

@MainActor
func probe_SwiftData_Store_delete_unsaved_optional_child(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("delete_unsaved_optional_child", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let parent = Parent("parent")
        let kept = Child(1, parent: parent)
        context.insert(kept)
        try context.save()
        let child = Child(2, parent: parent)
        context.insert(child)
        func observe(_ phase: String) {
            r.record(phase + ".attached", child.modelContext === context)
            r.record(phase + ".deleted", child.isDeleted)
            r.record(phase + ".changes", [context.hasChanges, child.hasChanges, parent.hasChanges])
            r.record(phase + ".arrays", [context.insertedModelsArray.count, context.changedModelsArray.count, context.deletedModelsArray.count])
            r.record(phase + ".listed", [context.insertedModelsArray.contains { $0 === child }, context.changedModelsArray.contains { $0 === child }, context.deletedModelsArray.contains { $0 === child }])
            r.record(phase + ".parentMembers", parent.children.count)
            r.record(phase + ".parentContains", [parent.children.contains { $0 === kept }, parent.children.contains { $0 === child }])
            r.record(phase + ".childParent", [child.parent === parent, child.parent == nil])
        }
        observe("inserted")
        context.delete(child)
        observe("deleted")
        try context.save()
        observe("saved")
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>())
        r.record("storedParents", parents.map { $0.name })
        r.record("storedMembers", parents.map { $0.children.map { $0.code }.sorted() })
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)]))
        r.record("storedChildren", children.map { $0.code })
    } catch {
        let nsError = error as NSError
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", nsError.domain)
        r.record("errorCode", nsError.code)
    }
}
