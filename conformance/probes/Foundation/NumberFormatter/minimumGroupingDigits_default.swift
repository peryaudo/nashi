// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumGroupingDigits_default(_ r: Recorder) {
    if #available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US")
        r.record("unconfigured", f.minimumGroupingDigits)
        f.numberStyle = .decimal
        r.record("decimal", f.minimumGroupingDigits)
    } else {
        r.record("available", false)
    }
}
