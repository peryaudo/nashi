// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Target {
    var code: Int
    init(_ code: Int) { self.code = code }
}

@Model
private final class Owner {
    var code: Int
    var target: Target
    init(_ code: Int, target: Target) {
        self.code = code
        self.target = target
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
func probe_SwiftData_StoreOnDisk_failed_save_reopen(_ r: Recorder) {
    let schema = Schema([Owner.self, Target.self])
    let config = ModelConfiguration("nashi_disk_failed_save_reopen", schema: schema)
    do {
        try removeStore(config.url)
        defer { try? removeStore(config.url) }
        func open() throws -> ModelContext {
            let container = try ModelContainer(for: schema, configurations: [config])
            let context = ModelContext(container)
            context.autosaveEnabled = false
            return context
        }
        do {
            let context = try open()
            context.insert(Owner(1, target: Target(2)))
            try context.save()
        }
        do {
            let context = try open()
            if let target = try context.fetch(FetchDescriptor<Target>()).first { context.delete(target) }
            do { try context.save(); r.record("saved", true) }
            catch { recordError(error, r, prefix: "save.") }
            r.record("pending", context.hasChanges)
        }
        let context = try open()
        r.record("ownerCount", try context.fetchCount(FetchDescriptor<Owner>()))
        r.record("targetCount", try context.fetchCount(FetchDescriptor<Target>()))
    } catch { recordError(error, r) }
}
