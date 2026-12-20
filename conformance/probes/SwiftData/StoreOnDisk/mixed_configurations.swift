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
func probe_SwiftData_StoreOnDisk_mixed_configurations(_ r: Recorder) {
    let first = ModelConfiguration("nashi_disk_mixed_configurations_a", schema: Schema([Row.self]), isStoredInMemoryOnly: false)
    let second = ModelConfiguration("nashi_disk_mixed_configurations_b", schema: Schema([Other.self]), isStoredInMemoryOnly: true)
    let schema = Schema([Row.self, Other.self])
    r.record("sameURL", first.url == second.url)
    do {
        try removeStore(first.url)
        defer { try? removeStore(first.url) }
        do {
            let container = try ModelContainer(for: schema, configurations: [first, second])
            let context = ModelContext(container)
            context.autosaveEnabled = false
            context.insert(Row(1, "row"))
            context.insert(Other(7))
            try context.save()
            r.record("savedRows", try context.fetch(FetchDescriptor<Row>()).map { $0.label })
            r.record("savedOthers", try context.fetch(FetchDescriptor<Other>()).map { $0.value })
        }
        r.record("diskFileExists", FileManager.default.fileExists(atPath: first.url.path))
        let container = try ModelContainer(for: schema, configurations: [first, second])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        r.record("rows", try context.fetch(FetchDescriptor<Row>()).map { $0.label })
        r.record("others", try context.fetch(FetchDescriptor<Other>()).map { $0.value })
    } catch { recordError(error, r) }
}
