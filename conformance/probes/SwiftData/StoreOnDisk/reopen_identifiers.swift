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
func probe_SwiftData_StoreOnDisk_reopen_identifiers(_ r: Recorder) {
    let schema = Schema([Row.self])
    let config = ModelConfiguration("nashi_disk_reopen_identifiers", schema: schema, isStoredInMemoryOnly: false)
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
        let identifier: PersistentIdentifier
        let encoded: Data
        do {
            let context = try open()
            let row = Row(1, "a")
            context.insert(row)
            context.insert(Row(2, "b"))
            context.insert(Row(3, "c"))
            try context.save()
            identifier = row.persistentModelID
            encoded = try JSONEncoder().encode(identifier)
        }
        do {
            let context = try open()
            let before: Row? = context.registeredModel(for: identifier)
            r.record("registeredBefore", before != nil)
            let rows = try context.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)]))
            if let row = rows.first {
                let after: Row? = context.registeredModel(for: identifier)
                r.record("matches", [row.persistentModelID == identifier,
                    row.persistentModelID.storeIdentifier == identifier.storeIdentifier,
                    row.persistentModelID == (try JSONDecoder().decode(PersistentIdentifier.self, from: encoded)),
                    after === row])
            }
            context.insert(Row(4, "d"))
            try context.save()
        }
        let finalContext = try open()
        let rows = try finalContext.fetch(FetchDescriptor<Row>())
        r.record("distinct", Set(rows.map { $0.persistentModelID }).count)
        r.record("count", rows.count)
    } catch {
        recordError(error, r)
    }
}
