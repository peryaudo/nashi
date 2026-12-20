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


@ModelActor
private actor StoreWorker {
    func write() throws {
        modelContext.autosaveEnabled = false
        modelContext.insert(Row(7, "actor"))
        try modelContext.save()
    }
}

@MainActor
func probe_SwiftData_StoreOnDisk_model_actor_reopen(_ r: Recorder) {
    let schema = Schema([Row.self])
    let config = ModelConfiguration("nashi_disk_model_actor_reopen", schema: schema)
    do {
        try removeStore(config.url)
        defer { try? removeStore(config.url) }
        do {
            let container = try ModelContainer(for: schema, configurations: [config])
            let actor = StoreWorker(modelContainer: container)
            var finished = false
            var failure: String?
            let task = Task { @MainActor in
                do { try await actor.write() }
                catch { failure = String(describing: type(of: error)) }
                finished = true
            }
            guard ProbeRunLoop.run(until: { finished }) else {
                task.cancel()
                r.record("timeout", true)
                return
            }
            r.record("actorError", failure)
        }
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        r.record("labels", try context.fetch(FetchDescriptor<Row>()).map { $0.label })
    } catch { recordError(error, r) }
}
