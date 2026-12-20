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
func probe_SwiftData_Store_delete_required_parent_child_reference(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("delete_required_parent_child_reference", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let parent = Parent("parent")
        let child = Child(1, parent: parent)
        context.insert(child)
        try context.save()
        context.delete(parent)
        try context.save()
        let reader = ModelContext(container)
        let rows = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)]))
        r.record("storedChildren", rows.map { $0.code })
        r.record("storedParentNames", rows.map { $0.parent.name })
    } catch {
        let nsError = error as NSError
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", nsError.domain)
        r.record("errorCode", nsError.code)
    }
}
