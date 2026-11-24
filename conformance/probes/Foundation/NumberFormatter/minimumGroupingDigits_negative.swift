// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumGroupingDigits_negative(_ r: Recorder) {
    if #available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US")
        f.numberStyle = .decimal
        f.minimumGroupingDigits = -1
        r.record("readBack", f.minimumGroupingDigits)
        r.record("string", f.string(from: 1234))
    } else {
        r.record("available", false)
    }
}
