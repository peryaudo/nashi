// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_other_forms_other(_ r: Recorder) {
    let ids = ["es_LR@measure=imperial", "cy_GB@measure=metric-system", "es_US@measure=x_1-y",
               "en_MM@measure=Imperial", "es_US@measure=x:y", "wxyz", "qabc_Cyrl", "welshman",
               "en_Grek", "cy_Shaw", "nv_Arab", "de_Shaw"]
    for s in ids {
        let own = NSLocale(localeIdentifier: s)
        let bridged = Locale(identifier: s) as NSLocale
        r.record("i:" + s, [own, bridged].map { ($0.object(forKey: .measurementSystem) as? String) ?? "none" })
    }
}
