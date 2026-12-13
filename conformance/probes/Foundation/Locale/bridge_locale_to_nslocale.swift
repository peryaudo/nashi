// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_bridge_locale_to_nslocale(_ r: Recorder) {
    let l = Locale(identifier: "fr_FR")
    let n = l as NSLocale
    r.record("identifier", n.localeIdentifier)
    r.record("className", NSStringFromClass(type(of: n)) == "NSLocale")
    r.record("roundTrip", (n as Locale) == l)
    r.record("roundTripIdentifier", (n as Locale).identifier)
    let c = Locale.current as NSLocale
    r.record("currentBack", (c as Locale) == Locale.current)
    let a = Locale.autoupdatingCurrent as NSLocale
    r.record("autoBack", (a as Locale) == Locale.autoupdatingCurrent)
    r.record("autoBackIsCurrent", (a as Locale) == Locale.current)
    r.record("autoIdentifier", a.localeIdentifier)
}
