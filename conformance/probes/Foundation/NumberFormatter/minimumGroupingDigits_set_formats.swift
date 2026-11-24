// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumGroupingDigits_set_formats(_ r: Recorder) {
    if #available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US")
        f.numberStyle = .decimal
        f.minimumGroupingDigits = 2
        r.record("readBack", f.minimumGroupingDigits)
        r.record("strings", [1234, 12345, 999, 1234567].map { f.string(from: NSNumber(value: $0)) })
    } else {
        r.record("available", false)
    }
}
