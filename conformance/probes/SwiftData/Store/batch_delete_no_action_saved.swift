// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var name: String
    @Relationship(deleteRule: .noAction, inverse: \Child.parent) var children: [Child] = []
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
func probe_SwiftData_Store_batch_delete_no_action_saved(_ r: Recorder) {
    for batch in [true, false] {
        let key = batch ? "batch" : "single"
        do {
            let (container, context) = try makeContext("batch_delete_no_action_saved_" + key, [Parent.self, Child.self])
            let parents = [Parent("a"), Parent("b")]
            let children = [Child(1), Child(2), Child(3)]
            for parent in parents { context.insert(parent) }
            for child in children { context.insert(child) }
            children[0].parent = parents[0]
            children[1].parent = parents[0]
            children[2].parent = parents[1]
            try context.save()
            attempt(r, key + ".call") {
                let predicate = #Predicate<Parent> { $0.name == "a" }
                if batch {
                    try context.delete(model: Parent.self, where: predicate)
                } else {
                    for match in try context.fetch(FetchDescriptor(predicate: predicate)) { context.delete(match) }
                }
            }
            r.record(key + ".called.hasChanges", context.hasChanges)
            r.record(key + ".called.parentsDeleted", parents.map { $0.isDeleted })
            r.record(key + ".called.childrenDeleted", children.map { $0.isDeleted })
            r.record(key + ".called.deletedModels", context.deletedModelsArray.count)
            attempt(r, key + ".save") { try context.save() }
            r.record(key + ".saved.hasChanges", context.hasChanges)
            let reader = ModelContext(container)
            let storedParents = try reader.fetch(FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.name)]))
            r.record(key + ".stored.parents", storedParents.map { $0.name })
            let identifiers = children.map { $0.persistentModelID }
            r.record(key + ".stored.members", storedParents.map { parent -> [Int] in
                parent.children.map { child -> Int in (identifiers.firstIndex(of: child.persistentModelID) ?? -1) + 1 }.sorted()
            })
            let storedChildren = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)]))
            r.record(key + ".stored.children", storedChildren.map { $0.code })
            let parentIdentifiers = parents.map { $0.persistentModelID }
            r.record(key + ".stored.links", storedChildren.map { child -> String in
                guard let parent = child.parent else { return "nil" }
                guard let index = parentIdentifiers.firstIndex(of: parent.persistentModelID) else { return "unknown" }
                return ["a", "b"][index]
            })
        } catch {
            r.record(key + ".setupOrFetchError", String(describing: type(of: error)))
        }
    }
}
