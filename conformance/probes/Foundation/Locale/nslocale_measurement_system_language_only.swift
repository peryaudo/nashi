// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_language_only(_ r: Recorder) {
    let ids = ["en", "my", "cy", "haw", "chr", "vai", "fr", "und", "xx",
               "en_POSIX", "en_Latn", "zh-Hans", "my_Mymr", "en_001",
               "en@ms=uksystem", "my@ms=metric", "en@measure=metric", "my@measure=ussystem",
               "en@rg=gbzzzz", "fr@rg=uszzzz", "en@currency=GBP"]
    for s in ids {
        let own = NSLocale(localeIdentifier: s)
        let bridged = Locale(identifier: s) as NSLocale
        r.record("i:" + s, [own, bridged].map { ($0.object(forKey: .measurementSystem) as? String) ?? "none" })
    }
}
