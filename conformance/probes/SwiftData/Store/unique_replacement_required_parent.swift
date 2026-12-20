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
    @Attribute(.unique) var code: Int
    var label: String
    var parent: Parent
    init(_ code: Int, _ label: String, parent: Parent) {
        self.code = code
        self.label = label
        self.parent = parent
    }
}

@MainActor
func probe_SwiftData_Store_unique_replacement_required_parent(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("unique_replacement_required_parent", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let first = Parent("first")
        let second = Parent("second")
        let original = Child(1, "original", parent: first)
        context.insert(original)
        context.insert(second)
        try context.save()
        let identifier = original.persistentModelID
        let incoming = Child(1, "incoming", parent: second)
        func observe(_ phase: String) {
            for parent in [first, second] {
                r.record(phase + "." + parent.name + ".count", parent.children.count)
                r.record(phase + "." + parent.name + ".identity", [parent.children.filter { $0 === original }.count, parent.children.filter { $0 === incoming }.count])
                r.record(phase + "." + parent.name + ".labels", parent.children.map { $0.label }.sorted())
            }
            r.record(phase + ".childParents", [original.parent.name, incoming.parent.name])
            r.record(phase + ".attached", [original.modelContext === context, incoming.modelContext === context])
        }
        context.insert(incoming)
        observe("beforeSave")
        try context.save()
        observe("afterSave")
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.name)]))
        r.record("storedParentNames", parents.map { $0.name })
        r.record("storedParentMembers", parents.map { $0.children.map { $0.label }.sorted() })
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.label)]))
        r.record("storedLabels", children.map { $0.label })
        r.record("storedParents", children.map { $0.parent.name })
        r.record("storedIdentity", children.map { $0.persistentModelID == identifier })
    } catch {
        let nsError = error as NSError
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", nsError.domain)
        r.record("errorCode", nsError.code)
    }
}
