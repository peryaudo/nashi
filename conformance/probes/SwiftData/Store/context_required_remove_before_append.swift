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
    var parent: Parent
    init(_ code: Int, parent: Parent) {
        self.parent = parent
        self.code = code
    }
}

@MainActor
func probe_SwiftData_Store_context_required_remove_before_append(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("context_required_remove_before_append", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let removing = ModelContext(container)
        let appending = ModelContext(container)
        removing.autosaveEnabled = false
        appending.autosaveEnabled = false
        let original = Parent(1)
        let removed = Child(10, parent: original)
        let retained = Child(20, parent: original)
        for child in [removed, retained] where !original.children.contains(where: { $0 === child }) {
            original.children.append(child)
        }
        removing.insert(original)
        try removing.save()
        guard let held = try appending.fetch(FetchDescriptor<Parent>()).first else {
            r.record("initialMissing", true)
            return
        }
        // Materialize the original membership in both contexts before either mutation.
        func observe(_ phase: String) {
            r.record(phase + ".members", [original.children.map { $0.code }.sorted(), held.children.map { $0.code }.sorted()])
            r.record(phase + ".changes", [removing.hasChanges, appending.hasChanges, original.hasChanges, held.hasChanges, removed.hasChanges, retained.hasChanges])
            r.record(phase + ".removingArrays", [removing.insertedModelsArray.count, removing.changedModelsArray.count, removing.deletedModelsArray.count])
            r.record(phase + ".appendingArrays", [appending.insertedModelsArray.count, appending.changedModelsArray.count, appending.deletedModelsArray.count])
        }
        func save(_ context: ModelContext, _ phase: String) {
            do {
                try context.save()
                r.record(phase + ".saved", true)
            } catch {
                let nsError = error as NSError
                r.record(phase + ".errorType", String(describing: type(of: error)))
                r.record(phase + ".errorDomain", nsError.domain)
                r.record(phase + ".errorCode", nsError.code)
                r.record(phase + ".validation", (error as? SwiftDataError) == .modelValidationFailure)
            }
        }
        observe("initial")
        original.children.removeAll { $0 === removed }
        let added = Child(30, parent: held)
        if !held.children.contains(where: { $0 === added }) { held.children.append(added) }
        if added.modelContext == nil { appending.insert(added) }
        observe("pending")
        save(removing, "removeSave")
        observe("afterRemoveSave")
        save(appending, "appendSave")
        observe("afterAppendSave")
        save(removing, "removeRetry")
        observe("afterRemoveRetry")
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.code)]))
        r.record("storedParentCodes", parents.map { $0.code })
        r.record("storedMembership", parents.map { $0.children.map { $0.code }.sorted() })
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)]))
        r.record("storedChildCodes", children.map { $0.code })
        r.record("storedChildParents", children.map { $0.parent.code })
    } catch {
        let nsError = error as NSError
        r.record("setupOrFetchErrorType", String(describing: type(of: error)))
        r.record("setupOrFetchErrorDomain", nsError.domain)
        r.record("setupOrFetchErrorCode", nsError.code)
    }
}
