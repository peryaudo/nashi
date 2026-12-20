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
func probe_SwiftData_Store_delete_required_endpoints_parent_first(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("delete_required_endpoints_parent_first", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let parent = Parent("parent")
        let child = Child(1, parent: parent)
        context.insert(child)
        try context.save()
        func observe(_ phase: String) {
            r.record(phase + ".attached", [parent.modelContext === context, child.modelContext === context])
            r.record(phase + ".deleted", [parent.isDeleted, child.isDeleted])
            r.record(phase + ".changes", [context.hasChanges, parent.hasChanges, child.hasChanges])
            r.record(phase + ".arrays", [context.insertedModelsArray.count, context.changedModelsArray.count, context.deletedModelsArray.count])
            r.record(phase + ".deletedListed", [context.deletedModelsArray.contains { $0 === parent }, context.deletedModelsArray.contains { $0 === child }])
            r.record(phase + ".parentMembers", parent.children.count)
            r.record(phase + ".containsChild", parent.children.contains { $0 === child })
        }
        observe("initial")
        context.delete(parent)
        observe("firstDeletion")
        context.delete(child)
        observe("bothDeleted")
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            let nsError = error as NSError
            r.record("saveErrorType", String(describing: type(of: error)))
            r.record("saveErrorDomain", nsError.domain)
            r.record("saveErrorCode", nsError.code)
        }
        observe("afterSave")
        let reader = ModelContext(container)
        r.record("storedParentCount", try reader.fetchCount(FetchDescriptor<Parent>()))
        r.record("storedChildCount", try reader.fetchCount(FetchDescriptor<Child>()))
        let parents = try reader.fetch(FetchDescriptor<Parent>())
        r.record("storedMembershipCounts", parents.map { $0.children.count })
    } catch {
        let nsError = error as NSError
        r.record("setupOrCountErrorType", String(describing: type(of: error)))
        r.record("setupOrCountErrorDomain", nsError.domain)
        r.record("setupOrCountErrorCode", nsError.code)
    }
}
