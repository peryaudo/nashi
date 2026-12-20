// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit


@MainActor
func probe_SwiftData_Store_compile_errors(_ r: Recorder) {
    let check: (SwiftDataError, any Error) -> Void = { error, other in
        let _: [SwiftDataError] = [.includePendingChangesWithBatchSize, .sortingPendingChangesWithIdentifiers, .unsupportedKeyPath, .unsupportedPredicate, .unsupportedSortDescriptor, .historyTokenExpired, .invalidTransactionFetchRequest, .configurationFileNameContainsInvalidCharacters, .configurationFileNameTooLong, .configurationSchemaNotFoundInContainerSchema, .duplicateConfiguration, .loadIssueModelContainer, .modelValidationFailure, .missingModelContext, .backwardMigration, .unknownSchema]
        _ = error == error
        _ = error ~= other
        var hasher = Hasher()
        error.hash(into: &hasher)
    }
    _ = check
    r.record("compiles", true)
}
