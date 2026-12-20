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
func probe_SwiftData_Store_context_sequential_required_child_parent_fetch(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("context_sequential_required_child_parent_fetch", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let first = ModelContext(container)
        let second = ModelContext(container)
        first.autosaveEnabled = false
        second.autosaveEnabled = false
        let held = Parent("original")
        first.insert(held)
        try first.save()
        guard let copy = try second.fetch(FetchDescriptor<Parent>()).first else {
            r.record("initialMissing", true)
            return
        }
        copy.name = "updated"
        try second.save()
        r.record("secondName", copy.name)
        r.record("secondChanged", second.hasChanges)
        func observe(_ phase: String) {
            r.record(phase + ".name", held.name)
            r.record(phase + ".parentChanged", held.hasChanges)
            r.record(phase + ".contextChanged", first.hasChanges)
            r.record(phase + ".parentListed", first.changedModelsArray.contains { $0 === held })
            r.record(phase + ".members", held.children.map { $0.code }.sorted())
        }
        observe("beforeInsert")
        let child = Child(10, parent: held)
        first.insert(child)
        observe("beforeSave")
        r.record("heldInverseBeforeSave", child.parent === held)
        let all = try first.fetch(FetchDescriptor<Parent>())
        r.record("allNames", all.map { $0.name })
        r.record("allIdentity", all.map { $0 === held })
        observe("afterAllFetch")
        let predicate = #Predicate<Parent> { $0.name == "updated" }
        let matching = try first.fetch(FetchDescriptor<Parent>(predicate: predicate))
        r.record("matchingNames", matching.map { $0.name })
        r.record("matchingIdentity", matching.map { $0 === held })
        observe("afterPredicateFetch")
        r.record("childChanged", child.hasChanges)
        r.record("contextChanged", first.hasChanges)
    } catch {
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", (error as NSError).domain)
        r.record("errorCode", (error as NSError).code)
    }
}
