// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_k10_compare_type_and_locale_kinds(_ r: Recorder) {
    let n = NSNumber(value: Int(7))
    let m = NSNumber(value: Int(8))
    let c: ComparisonResult = n.compare(m)
    r.record("ascending", c == .orderedAscending)
    r.record("nil", n.description(withLocale: nil))
    r.record("locale", n.description(withLocale: Locale(identifier: "en_US")))
    r.record("nsLocale", n.description(withLocale: NSLocale(localeIdentifier: "en_US")))
}
