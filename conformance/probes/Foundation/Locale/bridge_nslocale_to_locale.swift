// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_bridge_nslocale_to_locale(_ r: Recorder) {
    for s in ["", "xx_YY", "en-US", "en_US", "zh-Hant-HK"] {
        let n = NSLocale(localeIdentifier: s)
        let l = n as Locale
        r.record("i:" + s, [l.identifier, "\(l == Locale(identifier: s))", "\(l == Locale(identifier: n.localeIdentifier))"])
    }
    r.record("conditional", (NSLocale(localeIdentifier: "de_DE") as Any) is Locale)
    r.record("systemClass", NSLocale.system.identifier)
}
