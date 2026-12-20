// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Values {
    var code: Int
    var number: Double
    init(_ code: Int, _ number: Double) {
        self.code = code
        self.number = number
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
func probe_SwiftData_StoreOnDisk_floating_point_boundaries(_ r: Recorder) {
    let schema = Schema([Values.self])
    let config = ModelConfiguration("nashi_disk_floating_point_boundaries", schema: schema)
    do {
        try removeStore(config.url)
        defer { try? removeStore(config.url) }
        do {
            let container = try ModelContainer(for: schema, configurations: [config])
            let context = ModelContext(container)
            context.autosaveEnabled = false
            for (index, value) in [-0.0, Double.infinity, -Double.infinity, Double.nan].enumerated() {
                context.insert(Values(index, value))
            }
            try context.save()
        }
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let rows = try context.fetch(FetchDescriptor<Values>(sortBy: [SortDescriptor(\Values.code)]))
        r.record("codes", rows.map { $0.code })
        r.record("zero", rows.map { $0.number == 0 })
        r.record("negative", rows.map { !$0.number.isNaN && $0.number.sign == .minus })
        r.record("infinite", rows.map { $0.number.isInfinite })
        r.record("nan", rows.map { $0.number.isNaN })
    } catch { recordError(error, r) }
}
