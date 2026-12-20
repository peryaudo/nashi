// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Owner {
    var code: Int
    @Relationship(inverse: \Target.owners) var targets: [Target] = []
    init(_ code: Int) { self.code = code }
}

@Model
private final class Target {
    var code: Int
    var owners: [Owner] = []
    init(_ code: Int) { self.code = code }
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
func probe_SwiftData_StoreOnDisk_many_to_many_reopen(_ r: Recorder) {
    let schema = Schema([Owner.self, Target.self])
    let config = ModelConfiguration("nashi_disk_many_to_many_reopen", schema: schema)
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
            let a = Owner(1), b = Owner(2)
            let x = Target(3), y = Target(4)
            a.targets = [x, y]
            b.targets = [x]
            context.insert(a)
            context.insert(b)
            try context.save()
        }
        let context = try open()
        let owners = try context.fetch(FetchDescriptor<Owner>(sortBy: [SortDescriptor(\Owner.code)]))
        let targets = try context.fetch(FetchDescriptor<Target>(sortBy: [SortDescriptor(\Target.code)]))
        r.record("members", owners.map { $0.targets.map { $0.code }.sorted() })
        r.record("inverse", targets.map { $0.owners.map { $0.code }.sorted() })
    } catch { recordError(error, r) }
}
