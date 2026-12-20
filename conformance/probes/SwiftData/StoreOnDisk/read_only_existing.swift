// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    var label: String
    init(_ number: Int, _ label: String) {
        self.number = number
        self.label = label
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
func probe_SwiftData_StoreOnDisk_read_only_existing(_ r: Recorder) {
    let schema = Schema([Row.self])
    let config = ModelConfiguration("nashi_disk_read_only_existing", schema: schema, isStoredInMemoryOnly: false)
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
            context.insert(Row(1, "saved"))
            try context.save()
        }
        do {
            let readonly = ModelConfiguration(config.name, schema: schema, url: config.url, allowsSave: false)
            let container = try ModelContainer(for: schema, configurations: [readonly])
            let context = ModelContext(container)
            context.autosaveEnabled = false
            r.record("before", try context.fetch(FetchDescriptor<Row>()).map { $0.label })
            context.insert(Row(2, "pending"))
            do { try context.save(); r.record("saved", true) }
            catch { recordError(error, r, prefix: "save.") }
            r.record("pending", context.hasChanges)
        }
        let finalContext = try open()
        r.record("after", try finalContext.fetch(FetchDescriptor<Row>()).map { $0.label }.sorted())
    } catch {
        recordError(error, r)
    }
}
