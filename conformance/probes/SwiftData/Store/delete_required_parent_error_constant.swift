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
func probe_SwiftData_Store_delete_required_parent_error_constant(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("delete_required_parent_error_constant", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let parent = Parent("parent")
        let child = Child(1, parent: parent)
        context.insert(child)
        try context.save()
        r.record("initialCounts", [try context.fetchCount(FetchDescriptor<Parent>()), try context.fetchCount(FetchDescriptor<Child>())])
        context.delete(parent)
        r.record("pending", [context.hasChanges, parent.isDeleted, child.isDeleted])
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            let nsError = error as NSError
            r.record("saveErrorType", String(describing: type(of: error)))
            r.record("saveErrorDomain", nsError.domain)
            r.record("saveErrorCode", nsError.code)
            let candidates: [(String, SwiftDataError)] = [
                ("includePendingChangesWithBatchSize", .includePendingChangesWithBatchSize),
                ("sortingPendingChangesWithIdentifiers", .sortingPendingChangesWithIdentifiers),
                ("unsupportedKeyPath", .unsupportedKeyPath),
                ("unsupportedPredicate", .unsupportedPredicate),
                ("unsupportedSortDescriptor", .unsupportedSortDescriptor),
                ("historyTokenExpired", .historyTokenExpired),
                ("invalidTransactionFetchRequest", .invalidTransactionFetchRequest),
                ("configurationFileNameContainsInvalidCharacters", .configurationFileNameContainsInvalidCharacters),
                ("configurationFileNameTooLong", .configurationFileNameTooLong),
                ("configurationSchemaNotFoundInContainerSchema", .configurationSchemaNotFoundInContainerSchema),
                ("duplicateConfiguration", .duplicateConfiguration),
                ("loadIssueModelContainer", .loadIssueModelContainer),
                ("modelValidationFailure", .modelValidationFailure),
                ("missingModelContext", .missingModelContext),
                ("backwardMigration", .backwardMigration),
                ("unknownSchema", .unknownSchema)
            ]
            r.record("matchingConstants", candidates.filter { $0.1 == (error as? SwiftDataError) }.map { $0.0 })
        }
        r.record("afterSave", [context.hasChanges, parent.isDeleted, child.isDeleted, child.modelContext === context])
        let reader = ModelContext(container)
        r.record("storedParentCount", try reader.fetchCount(FetchDescriptor<Parent>()))
        r.record("storedChildCount", try reader.fetchCount(FetchDescriptor<Child>()))
    } catch {
        let nsError = error as NSError
        r.record("setupOrCountErrorType", String(describing: type(of: error)))
        r.record("setupOrCountErrorDomain", nsError.domain)
        r.record("setupOrCountErrorCode", nsError.code)
    }
}
