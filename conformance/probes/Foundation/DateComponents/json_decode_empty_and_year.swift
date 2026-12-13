// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_json_decode_empty_and_year(_ r: Recorder) {
    func show(_ c: DateComponents) -> String {
        let f: [Int?] = [c.era, c.year, c.month, c.day, c.hour, c.minute, c.second, c.nanosecond, c.weekday, c.weekdayOrdinal, c.quarter, c.weekOfMonth, c.weekOfYear, c.yearForWeekOfYear, c.dayOfYear]
        return f.map { $0.map { String($0) } ?? "nil" }.joined(separator: ",")
    }
    let dec = JSONDecoder()
    let a = try! dec.decode(DateComponents.self, from: Data("{}".utf8))
    r.record("empty", show(a))
    let b = try! dec.decode(DateComponents.self, from: Data("{\"year\": 2024}".utf8))
    r.record("year", show(b))
}
