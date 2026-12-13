// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_measure_alphabet(_ r: Recorder) {
    let ids = ["en_US@measure=imperial", "en_GB@measure=imperial", "fr_FR@measure=imperial",
               "en_US@measure=IMPERIAL", "en_US@measure=unknown-value", "en_GB@measure=unknown-value",
               "en_US@measure=a_b", "en_GB@measure=a_b", "en_US@measure=a-b", "en_GB@measure=123",
               "en_US@measure=-", "en_GB@measure=_", "en_US@measure=A_B-9",
               "en_US@measure=a.b", "en_GB@measure=a.b", "en_US@measure=a+b", "en_GB@measure=a/b",
               "en_US@measure=a b", "en_US@measure=imperial;rg=frzzzz", "en_GB@measure=a_b;ms=ussystem",
               "@measure=imperial"]
    for s in ids {
        let own = NSLocale(localeIdentifier: s)
        let bridged = Locale(identifier: s) as NSLocale
        r.record("i:" + s, [own, bridged].map { ($0.object(forKey: .measurementSystem) as? String) ?? "none" })
    }
}
