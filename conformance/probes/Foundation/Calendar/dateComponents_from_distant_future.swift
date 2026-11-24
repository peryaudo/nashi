// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_dateComponents_from_distant_future(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let date = Date.distantFuture
    let dc = cal.dateComponents([.era, .year], from: date)
    r.record("era", dc.era)
    r.record("year", dc.year)
}
