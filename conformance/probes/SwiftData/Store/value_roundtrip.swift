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

@MainActor
func probe_SwiftData_Store_value_roundtrip(_ r: Recorder) {
    do {
        let schema = Schema([Values.self])
        let config = ModelConfiguration("value_roundtrip", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        let original = Values()
        context.insert(original)
        try context.save()
        let other = ModelContext(container)
        let fetched = try other.fetch(FetchDescriptor<Values>())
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
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
