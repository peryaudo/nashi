// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@Model
private final class Row {
    var value: Int = 0
    init() {}
}

@MainActor
func probe_SwiftData_Store_read_only_container_error(_ r: Recorder) {
    let schema = Schema([Row.self])
    let configuration = ModelConfiguration("read_only_container_error", schema: schema, isStoredInMemoryOnly: true, allowsSave: false)
    do {
        let container = try ModelContainer(for: schema, configurations: [configuration])
        r.record("created", container.configurations.count)
    } catch {
        r.record("errorType", String(describing: type(of: error)))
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
        r.record("matchingConstants", candidates.filter { $0.1 == (error as? SwiftDataError) }.map { $0.0 })
    }
}
