// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var code: Int
    @Relationship(inverse: \Child.parent) var children: [Child] = []
    init(_ code: Int) { self.code = code }
}

@Model
private final class Child {
    var code: Int
    var parent: Parent?
    init(_ code: Int) { self.code = code }
}

@MainActor
func probe_SwiftData_Store_context_concurrent_append_optional(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("context_concurrent_append_optional", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let first = ModelContext(container)
        let second = ModelContext(container)
        first.autosaveEnabled = false
        second.autosaveEnabled = false
        let original = Parent(1)
        let initial = Child(10)
        original.children.append(initial)
        first.insert(original)
        try first.save()
        guard let held = try second.fetch(FetchDescriptor<Parent>()).first else {
            r.record("initialMissing", true)
            return
        }
        func observe(_ phase: String) {
            r.record(phase + ".members", [original.children.map { $0.code }.sorted(), held.children.map { $0.code }.sorted()])
            r.record(phase + ".changes", [first.hasChanges, second.hasChanges, original.hasChanges, held.hasChanges])
        }
        observe("initial")
        let firstNew = Child(20)
        let secondNew = Child(30)
        original.children.append(firstNew)
        held.children.append(secondNew)
        observe("appended")
        r.record("newParents", [firstNew.parent === original, secondNew.parent === held])
        try first.save()
        observe("firstSaved")
        do {
            try second.save()
            r.record("secondSaved", true)
        } catch {
            let nsError = error as NSError
            r.record("secondErrorType", String(describing: type(of: error)))
            r.record("secondErrorDomain", nsError.domain)
            r.record("secondErrorCode", nsError.code)
        }
        observe("afterSecondSave")
        r.record("heldNewParents", [firstNew.parent === original, secondNew.parent === held])
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.code)]))
        r.record("storedParentCodes", parents.map { $0.code })
        r.record("storedMembership", parents.map { $0.children.map { $0.code }.sorted() })
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)]))
        r.record("storedChildCodes", children.map { $0.code })
        r.record("storedChildParents", children.map { $0.parent?.code })
    } catch {
        let nsError = error as NSError
        r.record("setupOrFetchErrorType", String(describing: type(of: error)))
        r.record("setupOrFetchErrorDomain", nsError.domain)
        r.record("setupOrFetchErrorCode", nsError.code)
    }
}
