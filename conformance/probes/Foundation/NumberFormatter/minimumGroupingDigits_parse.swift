// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumGroupingDigits_parse(_ r: Recorder) {
    if #available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US")
        f.numberStyle = .decimal
        f.minimumGroupingDigits = 2
        r.record("grouped", f.number(from: "1,234")?.doubleValue)
        r.record("plain", f.number(from: "1234")?.doubleValue)
    } else {
        r.record("available", false)
    }
}
