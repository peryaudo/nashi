// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_maximumRange_japanese_era(_ r: Recorder) {
    var cal = Calendar(identifier: .japanese)
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    cal.locale = Locale(identifier: "ja_JP")
    let era = cal.maximumRange(of: .era)
    r.record("eraLower", era?.lowerBound)
    r.record("eraUpper", era?.upperBound)
    let year = cal.maximumRange(of: .year)
    r.record("yearLower", year?.lowerBound)
    r.record("yearUpper", year?.upperBound)
}
