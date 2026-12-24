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
    init(_ code: Int) { self.code = code }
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
func probe_SwiftData_Store_batch_delete_refusal_no_match(_ r: Recorder) {
    do {
        let (container, context) = try makeContext("batch_delete_refusal_no_match", [Parent.self, Child.self])
        let parent = Parent("a")
        let child = Child(1)
        context.insert(parent)
        context.insert(child)
        child.parent = parent
        try context.save()
        attempt(r, "call") { try context.delete(model: Child.self, where: #Predicate<Child> { $0.code == 9 }) }
        r.record("called.hasChanges", context.hasChanges)
        attempt(r, "save") { try context.save() }
        let reader = ModelContext(container)
        r.record("storedParentCount", try reader.fetchCount(FetchDescriptor<Parent>()))
        r.record("storedChildCount", try reader.fetchCount(FetchDescriptor<Child>()))
    } catch {
        r.record("setupOrFetchError", String(describing: type(of: error)))
    }
}
