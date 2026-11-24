// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumGroupingDigits_locale_default_es_ES(_ r: Recorder) {
    if #available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "es_ES")
        f.numberStyle = .decimal
        r.record("value", f.minimumGroupingDigits)
        r.record("strings", [1234, 12345].map { f.string(from: NSNumber(value: $0)) })
    } else {
        r.record("available", false)
    }
}
