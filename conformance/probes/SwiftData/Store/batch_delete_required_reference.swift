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
private func makeContext(_ name: String, _ types: [any PersistentModel.Type]) throws -> (ModelContainer, ModelContext) {
    let schema = Schema(types)
    let config = ModelConfiguration(name, schema: schema, isStoredInMemoryOnly: true)
    let container = try ModelContainer(for: schema, configurations: [config])
    let context = ModelContext(container)
    context.autosaveEnabled = false
    return (container, context)
}

@MainActor
private func attempt(_ r: Recorder, _ key: String, _ body: () throws -> Void) {
    do {
        try body()
        r.record(key + ".threw", false)
    } catch {
        let nsError = error as NSError
        r.record(key + ".threw", true)
        r.record(key + ".errorType", String(describing: type(of: error)))
        r.record(key + ".errorDomain", nsError.domain)
        r.record(key + ".errorCode", nsError.code)
    }
}

@MainActor
func probe_SwiftData_Store_batch_delete_required_reference(_ r: Recorder) {
    do {
        let (container, context) = try makeContext("batch_delete_required_reference", [Parent.self, Child.self])
        let parent = Parent("parent")
        let child = Child(1, parent: parent)
        context.insert(child)
        try context.save()
        let identifier = parent.persistentModelID
        attempt(r, "call") { try context.delete(model: Parent.self) }
        r.record("called", [context.hasChanges, parent.isDeleted, child.isDeleted])
        attempt(r, "save") { try context.save() }
        r.record("saved", [context.hasChanges, parent.isDeleted, child.isDeleted, child.modelContext === context])
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>())
        let children = try reader.fetch(FetchDescriptor<Child>())
        r.record("storedParentCount", parents.count)
        r.record("storedChildCount", children.count)
        r.record("storedMemberCounts", parents.map { $0.children.count })
        // A required reference to a missing row cannot be read, so it is read only beside its parent.
        if !parents.isEmpty {
            r.record("storedLinks", children.map { $0.parent.persistentModelID == identifier })
        }
    } catch {
        r.record("setupOrFetchError", String(describing: type(of: error)))
    }
}
