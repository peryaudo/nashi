// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_monthSymbols_chinese_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .chinese)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "zh_CN")
    r.record("count", cal.monthSymbols.count)
    r.record("symbols", cal.monthSymbols)
}
