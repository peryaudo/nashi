// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_json_encode_calendar_standalone_vs_nested(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    var modified = cal
    modified.firstWeekday = 3
    let enc = JSONEncoder()
    enc.outputFormatting = [.sortedKeys]
    r.record("standalone", String(data: try! enc.encode(cal), encoding: .utf8)!)
    r.record("standaloneModified", String(data: try! enc.encode(modified), encoding: .utf8)!)
    let nested = DateComponents(calendar: cal, year: 2024)
    r.record("nested", String(data: try! enc.encode(nested), encoding: .utf8)!)
    let nestedModified = DateComponents(calendar: modified, year: 2024)
    r.record("nestedModified", String(data: try! enc.encode(nestedModified), encoding: .utf8)!)
    let cur = DateComponents(calendar: Calendar.current, year: 2024)
    r.record("currentStandalone", String(data: try! enc.encode(Calendar.current), encoding: .utf8)!)
    r.record("currentNested", String(data: try! enc.encode(cur), encoding: .utf8)!)
}
