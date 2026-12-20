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


@Model
private final class Other {
    var value: Int
    init(_ value: Int) { self.value = value }
}

@MainActor
func probe_SwiftData_StoreOnDisk_schema_version(_ r: Recorder) {
    let initial = Schema([Row.self, Other.self])
    let name = "nashi_disk_schema_version"
    let config = ModelConfiguration(name, schema: initial)
    do {
        try removeStore(config.url)
        defer { try? removeStore(config.url) }
        do {
            let container = try ModelContainer(for: initial, configurations: [config])
            let context = ModelContext(container)
            context.autosaveEnabled = false
            context.insert(Row(1, "saved"))
            context.insert(Other(2))
            try context.save()
        }
        let changed = Schema([Row.self, Other.self], version: Schema.Version(2, 0, 0))
        let next = ModelConfiguration(name, schema: changed)
        let container = try ModelContainer(for: changed, configurations: [next])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        r.record("others", try context.fetch(FetchDescriptor<Other>()).map { $0.value })
        if changed.entity(for: Row.self) != nil {
            r.record("rows", try context.fetch(FetchDescriptor<Row>()).map { $0.label })
        }
    } catch { recordError(error, r) }
}
