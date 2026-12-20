// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var number: Int
    @Relationship(inverse: \Child.parent) var children: [Child] = []
    init(_ number: Int) { self.number = number }
}

@Model
private final class Child {
    var number: Int
    var parent: Parent?
    init(_ number: Int) { self.number = number }
}

private func removeStore(_ url: URL) throws {
    let manager = FileManager.default
    let directory = url.deletingLastPathComponent()
    if manager.fileExists(atPath: directory.path) {
        for file in try manager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            where file.lastPathComponent.hasPrefix(url.lastPathComponent) {
            try manager.removeItem(at: file)
        }
    }
}

private func recordError(_ error: Error, _ r: Recorder, prefix: String = "") {
    r.record(prefix + "errorType", String(describing: type(of: error)))
    if let error = error as? SwiftDataError {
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
        r.record(prefix + "matchingConstants", candidates.filter { $0.1 == error }.map { $0.0 })
    } else {
        let ns = error as NSError
        r.record(prefix + "errorDomain", ns.domain)
        r.record(prefix + "errorCode", ns.code)
    }
}

@MainActor
func probe_SwiftData_StoreOnDisk_lantern_festival_companions(_ r: Recorder) {
    let schema = Schema([Parent.self, Child.self])
    let config = ModelConfiguration("nashi_disk_lantern_festival_companions", schema: schema, isStoredInMemoryOnly: false)
    do {
        try removeStore(config.url)
        defer { try? removeStore(config.url) }
        func open() throws -> ModelContext {
            let container = try ModelContainer(for: schema, configurations: [config])
            container.mainContext.autosaveEnabled = false
            let context = ModelContext(container)
            context.autosaveEnabled = false
            return context
        }
        do {
            let context = try open()
            let parent = Parent(1)
            parent.children = [8, 4, 6].map { Child($0) }
            context.insert(parent)
            try context.save()
        }
        do {
            let context = try open()
            let parents = try context.fetch(FetchDescriptor<Parent>())
            let children = try context.fetch(FetchDescriptor<Child>())
            if let parent = parents.first {
                r.record("members", parent.children.map { $0.number }.sorted())
                r.record("inverse", children.allSatisfy { $0.parent === parent })
                r.record("sameObjects", children.allSatisfy { child in parent.children.contains { $0 === child } })
                parent.children.append(Child(99))
                try context.save()
            }
        }
        let context = try open()
        r.record("reopened", try context.fetch(FetchDescriptor<Child>()).map { $0.number }.sorted())
    } catch {
        recordError(error, r)
    }
}
