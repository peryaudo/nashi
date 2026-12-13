// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_keyword_values(_ r: Recorder) {
    let ids: [String] = ["en-US@cu=cad", "en-GB@rg=US", "en-GB@rg=uszzzz", "en-US@fw=mon", "en-US@hc=h23", "en-US@ms=metric", "en-US@ms=uksystem", "en-US@nu=jpanfin", "en-US@va=posix", "en-US@co=phonetic", "en-US@sd=usca", "en-US@tz=usnyc", "en_US@calendar=buddhist", "en-US-u-fw-mon", "en-US-u-hc-h23", "en-US-u-ms-metric", "en-US-u-nu-thai", "en-US-u-ca-japanese", "en-US@fw=xyz", "en-US@hc=h99", "en-US@ms=foo"]
    for s in ids {
        let l = Locale(identifier: s)
        r.record("i:" + s, [l.identifier, "\(l.currency?.identifier ?? "nil")", "\(l.currencySymbol ?? "nil")", "\(l.usesMetricSystem)", l.measurementSystem.identifier, "\(l.calendar.identifier)", "\(l.regionCode ?? "nil")", "\(l.region?.identifier ?? "nil")", "\(l.firstDayOfWeek)", "\(l.hourCycle)", l.numberingSystem.identifier, "\(l.variant?.identifier ?? "nil")", l.collation.identifier, "\(l.subdivision?.identifier ?? "nil")", "\(l.timeZone?.identifier ?? "nil")"])
    }
}
