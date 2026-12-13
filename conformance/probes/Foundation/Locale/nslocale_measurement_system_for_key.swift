// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_for_key(_ r: Recorder) {
    let ids = ["en_US", "en_GB", "fr_FR", "ja_JP", "en_US_POSIX", "my_MM", "en_LR", "", "root", "xx_YY",
               "en_US@ms=metric", "en_US@ms=uksystem", "fr_FR@ms=ussystem", "en_GB@ms=metric",
               "en_US@measure=metric", "fr_FR@measure=ussystem",
               "en_US@rg=gbzzzz", "en_GB@rg=uszzzz", "fr_FR@rg=uszzzz"]
    for s in ids {
        let own = NSLocale(localeIdentifier: s)
        let bridged = Locale(identifier: s) as NSLocale
        r.record("i:" + s, [own, bridged].map { ($0.object(forKey: .measurementSystem) as? String) ?? "none" })
    }
}
