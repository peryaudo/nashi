// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_for_key_other(_ r: Recorder) {
    let ids = ["es_US", "cy_GB", "de_AT", "es_LR", "en_MM", "en_IN@ms=uksystem", "fr_CA@ms=ussystem",
               "es_US@ms=metric", "en_AU@measure=ussystem", "en_GB@rg=frzzzz", "es_US@rg=gbzzzz"]
    for s in ids {
        let own = NSLocale(localeIdentifier: s)
        let bridged = Locale(identifier: s) as NSLocale
        r.record("i:" + s, [own, bridged].map { ($0.object(forKey: .measurementSystem) as? String) ?? "none" })
    }
}
