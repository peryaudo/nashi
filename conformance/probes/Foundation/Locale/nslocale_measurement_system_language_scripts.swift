// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_language_scripts(_ r: Recorder) {
    let ids = ["en_Shaw", "en-Shaw", "en_Dsrt", "en_Cyrl", "en_Arab", "cy_Cyrl", "gd_Arab", "kw_Grek",
               "my_Latn", "my_Shaw", "nv_Cyrl", "ik_Cyrl", "fr_Shaw", "fr_Dsrt", "und_Shaw", "und_Dsrt",
               "en_Shaw_POSIX", "en_Shaw@currency=GBP", "en_Shaw_US", "en_Dsrt_GB", "en_Qaaa"]
    for s in ids {
        let own = NSLocale(localeIdentifier: s)
        let bridged = Locale(identifier: s) as NSLocale
        r.record("i:" + s, [own, bridged].map { ($0.object(forKey: .measurementSystem) as? String) ?? "none" })
    }
}
