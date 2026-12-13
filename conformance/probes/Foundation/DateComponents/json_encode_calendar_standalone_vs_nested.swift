// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct CalMarker: Decodable {
    var current: Int?
    var firstWeekday: Int
}

private struct CompsMarker: Decodable {
    var calendar: CalMarker
}

func probe_Foundation_DateComponents_json_encode_calendar_standalone_vs_nested(_ r: Recorder) {
    let cal = Calendar.current
    var modified = cal
    modified.firstWeekday = cal.firstWeekday == 3 ? 4 : 3
    let enc = JSONEncoder()
    enc.outputFormatting = [.sortedKeys]
    let dec = JSONDecoder()
    func text(_ d: Data) -> String { String(data: d, encoding: .utf8)! }
    for (name, c) in [("current", cal), ("modified", modified)] {
        let standalone = try! enc.encode(c)
        let nested = try! enc.encode(DateComponents(calendar: c, year: 2024))
        r.record("\(name)NestedContainsStandalone", text(nested).contains(text(standalone)))
        r.record("\(name)NestedExact", text(nested) == "{\"calendar\":" + text(standalone) + ",\"year\":2024}")
        r.record("\(name)StandaloneMarker", try! dec.decode(CalMarker.self, from: standalone).current)
        r.record("\(name)NestedMarker", try! dec.decode(CompsMarker.self, from: nested).calendar.current)
        r.record("\(name)NestedFirstWeekdayMatches",
                 try! dec.decode(CompsMarker.self, from: nested).calendar.firstWeekday == c.firstWeekday)
    }
    r.record("modifiedFirstWeekdayChanged", modified.firstWeekday != cal.firstWeekday)
}
