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
func probe_SwiftData_Store_delete_saved_required_child(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("delete_saved_required_child", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let parent = Parent("parent")
        let removed = Child(1, parent: parent)
        let kept = Child(2, parent: parent)
        context.insert(removed)
        context.insert(kept)
        try context.save()
        func observe(_ phase: String) {
            r.record(phase + ".members", parent.children.count)
            r.record(phase + ".contains", [parent.children.contains { $0 === removed }, parent.children.contains { $0 === kept }])
            r.record(phase + ".deleted", removed.isDeleted)
            r.record(phase + ".attached", removed.modelContext === context)
            r.record(phase + ".pending", context.hasChanges)
        }
        observe("initial")
        context.delete(removed)
        observe("deleted")
        try context.save()
        observe("saved")
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>())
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
