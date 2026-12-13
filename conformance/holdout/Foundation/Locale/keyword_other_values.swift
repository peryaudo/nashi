// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_keyword_other_values(_ r: Recorder) {
    let ids: [String] = ["en-US@cu=eur", "en-GB@rg=de", "en-US@fw=sat", "en-US@hc=h11", "en-GB@ms=ussystem", "en-US@nu=arab", "en-US-u-cu-jpy", "en-US-u-fw-fri", "en-US-u-hc-h12", "en-US-u-rg-gbzzzz", "fr@calendar=islamic"]
    for s in ids {
        let l = Locale(identifier: s)
        r.record("i:" + s, [l.identifier, "\(l.currency?.identifier ?? "nil")", "\(l.currencySymbol ?? "nil")", "\(l.usesMetricSystem)", l.measurementSystem.identifier, "\(l.calendar.identifier)", "\(l.regionCode ?? "nil")", "\(l.region?.identifier ?? "nil")", "\(l.firstDayOfWeek)", "\(l.hourCycle)", l.numberingSystem.identifier, "\(l.variant?.identifier ?? "nil")", l.collation.identifier, "\(l.subdivision?.identifier ?? "nil")", "\(l.timeZone?.identifier ?? "nil")"])
    }
}
