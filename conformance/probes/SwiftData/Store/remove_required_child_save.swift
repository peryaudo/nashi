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
        self.code = code
        self.parent = parent
    }
}

@MainActor
func probe_SwiftData_Store_remove_required_child_save(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("remove_required_child_save", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let parent = Parent(1)
        let removed = Child(10, parent: parent)
        let kept = Child(20, parent: parent)
        context.insert(removed)
        context.insert(kept)
        try context.save()
        func observe(_ phase: String) {
            r.record(phase + ".members", parent.children.map { $0.code }.sorted())
            r.record(phase + ".changes", [context.hasChanges, parent.hasChanges, removed.hasChanges, kept.hasChanges])
            r.record(phase + ".deleted", [parent.isDeleted, removed.isDeleted, kept.isDeleted])
            r.record(phase + ".attached", [parent.modelContext === context, removed.modelContext === context, kept.modelContext === context])
            r.record(phase + ".arrays", [context.insertedModelsArray.count, context.changedModelsArray.count, context.deletedModelsArray.count])
        }
        observe("initial")
        parent.children.removeAll { $0 === removed }
        observe("removed")
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            let nsError = error as NSError
            r.record("saveErrorType", String(describing: type(of: error)))
            r.record("saveErrorDomain", nsError.domain)
            r.record("saveErrorCode", nsError.code)
            r.record("validation", (error as? SwiftDataError) == .modelValidationFailure)
        }
        observe("afterSave")
        let reader = ModelContext(container)
        let parents = try reader.fetch(FetchDescriptor<Parent>())
        r.record("storedMembership", parents.map { $0.children.map { $0.code }.sorted() })
        r.record("storedChildCount", try reader.fetchCount(FetchDescriptor<Child>()))
    } catch {
        let nsError = error as NSError
        r.record("setupOrFetchErrorType", String(describing: type(of: error)))
        r.record("setupOrFetchErrorDomain", nsError.domain)
        r.record("setupOrFetchErrorCode", nsError.code)
    }
}
