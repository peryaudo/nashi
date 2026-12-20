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
func probe_SwiftData_Store_delete_child_after_reparent(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("delete_child_after_reparent", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let first = Parent("first")
        let second = Parent("second")
        let child = Child(1, parent: first)
        let kept = Child(2, parent: second)
        context.insert(child)
        context.insert(kept)
        try context.save()
        func observe(_ phase: String) {
            r.record(phase + ".parentCounts", [first.children.count, second.children.count])
            r.record(phase + ".containsChild", [first.children.contains { $0 === child }, second.children.contains { $0 === child }])
            r.record(phase + ".containsKept", [first.children.contains { $0 === kept }, second.children.contains { $0 === kept }])
            r.record(phase + ".attached", child.modelContext === context)
            r.record(phase + ".deleted", child.isDeleted)
            r.record(phase + ".changes", [context.hasChanges, child.hasChanges, first.hasChanges, second.hasChanges])
            r.record(phase + ".arrays", [context.insertedModelsArray.count, context.changedModelsArray.count, context.deletedModelsArray.count])
            r.record(phase + ".listed", [context.changedModelsArray.contains { $0 === child }, context.deletedModelsArray.contains { $0 === child }])
        }
        observe("initial")
        child.parent = second
        observe("moved")
        r.record("movedReference", child.parent === second)
        context.delete(child)
        observe("deleted")
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            let nsError = error as NSError
            r.record("saveErrorType", String(describing: type(of: error)))
            r.record("saveErrorDomain", nsError.domain)
            r.record("saveErrorCode", nsError.code)
        }
        observe("afterSave")
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.name)]))
        r.record("storedParentNames", parents.map { $0.name })
        r.record("storedMembership", parents.map { $0.children.map { $0.code }.sorted() })
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)]))
        r.record("storedChildren", children.map { $0.code })
        r.record("storedChildParents", children.map { $0.parent.name })
    } catch {
        let nsError = error as NSError
        r.record("setupOrFetchErrorType", String(describing: type(of: error)))
        r.record("setupOrFetchErrorDomain", nsError.domain)
        r.record("setupOrFetchErrorCode", nsError.code)
    }
}
