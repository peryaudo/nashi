// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_unknown_measure(_ r: Recorder) {
    let ids = ["en_US@measure=unknown", "en_GB@measure=unknown", "fr_FR@measure=unknown",
               "my_MM@measure=xyz", "en@measure=unknown", "@measure=unknown",
               "en_US@measure=uksystem", "en_US@measure=METRIC", "en_US@measure=U.K.",
               "en_GB@measure=us", "en_US@measure=", "en_US@ms=unknown", "en_GB@ms=unknown",
               "en_US@measure=unknown;rg=gbzzzz", "en_GB@measure=unknown;ms=ussystem",
               "fr_FR@measure=ussystem;ms=unknown"]
    for s in ids {
        let own = NSLocale(localeIdentifier: s)
        let bridged = Locale(identifier: s) as NSLocale
        r.record("i:" + s, [own, bridged].map { ($0.object(forKey: .measurementSystem) as? String) ?? "none" })
    }
}
