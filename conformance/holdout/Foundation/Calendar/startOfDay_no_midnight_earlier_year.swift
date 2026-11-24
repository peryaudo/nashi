// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_startOfDay_no_midnight_earlier_year(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "America/Sao_Paulo")!
    cal.locale = Locale(identifier: "pt_BR")
    let date = Date(timeIntervalSinceReferenceDate: 529768800)  // 2017-10-15T14:00:00Z
    r.record("start", cal.startOfDay(for: date).timeIntervalSinceReferenceDate)
}
