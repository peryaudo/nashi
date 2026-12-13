// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_available_identifiers_repeat_stable(_ r: Recorder) {
    let a = Locale.availableIdentifiers
    let b = Locale.availableIdentifiers
    r.record("locale_same_order", a == b)
    let n1 = NSLocale.availableLocaleIdentifiers
    let n2 = NSLocale.availableLocaleIdentifiers
    r.record("nslocale_same_order", n1 == n2)
    r.record("count_equal", a.count == n1.count)
}
