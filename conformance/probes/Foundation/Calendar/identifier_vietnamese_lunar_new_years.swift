// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_vietnamese_lunar_new_years(_ r: Recorder) {
    var vn: [Int] = []
    var cn: [Int] = []
    var utc = Calendar(identifier: .gregorian)
    utc.timeZone = TimeZone(identifier: "UTC")!
    for y in 1968...1985 {
        let start = utc.date(from: DateComponents(year: y, month: 1, day: 1, hour: 12))!
        for (cid, isVN) in [(Calendar.Identifier.vietnamese, true), (.chinese, false)] {
            var cal = Calendar(identifier: cid)
            cal.timeZone = TimeZone(identifier: "UTC")!
            cal.locale = Locale(identifier: "en_US")
            var found = -1
            for i in 0..<80 {
                let d = start.addingTimeInterval(Double(i) * 86400)
                let dc = cal.dateComponents([.month, .day], from: d)
                if dc.month == 1 && dc.day == 1 { found = i; break }
            }
            if isVN { vn.append(found) } else { cn.append(found) }
        }
    }
    r.record("vietnamese", vn)
    r.record("chinese", cn)
}
