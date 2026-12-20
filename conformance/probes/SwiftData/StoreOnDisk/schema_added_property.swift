// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

private enum Before {
    @Model
    final class Entry {
        var code: Int
        init(_ code: Int) { self.code = code }
    }
}

private enum After {
    @Model
    final class Entry {
        var code: Int
        var note: String?
        init(_ code: Int) { self.code = code }
    }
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
func probe_SwiftData_StoreOnDisk_schema_added_property(_ r: Recorder) {
    let name = "nashi_disk_schema_added_property"
    let initial = Schema([Before.Entry.self])
    let config = ModelConfiguration(name, schema: initial)
    r.record("sameEntityName", Schema.entityName(for: Before.Entry.self) == Schema.entityName(for: After.Entry.self))
    do {
        try removeStore(config.url)
        defer { try? removeStore(config.url) }
        do {
            let container = try ModelContainer(for: initial, configurations: [config])
            let context = ModelContext(container)
            context.autosaveEnabled = false
            context.insert(Before.Entry(3))
            try context.save()
        }
        let changed = Schema([After.Entry.self])
        let next = ModelConfiguration(name, schema: changed)
        let container = try ModelContainer(for: changed, configurations: [next])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let rows = try context.fetch(FetchDescriptor<After.Entry>())
        r.record("codes", rows.map { $0.code })
        r.record("notesNil", rows.map { $0.note == nil })
    } catch { recordError(error, r) }
}
