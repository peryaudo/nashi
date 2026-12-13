// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_bridge_locale_other(_ r: Recorder) {
    let l = Locale(identifier: "ja_JP@calendar=japanese")
    let n = l as NSLocale
    r.record("identifier", n.localeIdentifier)
    r.record("roundTrip", (n as Locale) == l)
    r.record("properties", [n.calendarIdentifier, n.currencyCode ?? "nil", n.languageCode])
    r.record("nsCopy", (n.copy() as? NSLocale)?.localeIdentifier)
}
