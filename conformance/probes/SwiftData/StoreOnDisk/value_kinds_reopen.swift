// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

private struct Payload: Codable, Equatable {
    var count: Int
    var text: String
}
private enum Choice: String, Codable { case first, second }

@Model
private final class Values {
    var flag: Bool = true
    var integer: Int = Int.max
    var wide: Int64 = Int64.max
    var double: Double = -0.0
    var float: Float = 0.125
    var text: String = ""
    var date: Date = Date(timeIntervalSince1970: 1234)
    var bytes: Data = Data([0, 128, 255])
    var uuid: UUID = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
    var url: URL = URL(string: "https://example.invalid/item")!
    var decimal: Decimal = Decimal(123)
    var numbers: [String] = ["", "a"]
    var payload: Payload = Payload(count: 3, text: "test")
    var choice: Choice = Choice.second
    var optional: String?
    init() {}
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
func probe_SwiftData_StoreOnDisk_value_kinds_reopen(_ r: Recorder) {
    let schema = Schema([Values.self])
    let config = ModelConfiguration("nashi_disk_value_kinds_reopen", schema: schema)
    do {
        try removeStore(config.url)
        defer { try? removeStore(config.url) }
        let original = Values()
        do {
            let container = try ModelContainer(for: schema, configurations: [config])
            let context = ModelContext(container)
            context.autosaveEnabled = false
            context.insert(Values())
            try context.save()
        }
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let fetched = try context.fetch(FetchDescriptor<Values>())
        r.record("count", fetched.count)
        if let row = fetched.first {
            r.record("equal", [row.flag == original.flag, row.integer == original.integer,
                row.wide == original.wide, row.double == original.double, row.float == original.float,
                row.text == original.text, row.date == original.date, row.bytes == original.bytes,
                row.uuid == original.uuid, row.url == original.url, row.decimal == original.decimal,
                row.numbers == original.numbers, row.payload == original.payload,
                row.choice == original.choice, row.optional == original.optional])
            r.record("negativeZero", row.double.sign == .minus)
        }
    } catch { recordError(error, r) }
}
