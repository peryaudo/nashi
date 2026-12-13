// SPDX-License-Identifier: Apache-2.0
// K2: options left out at creation and at matching.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_k2_default_arguments(_ r: Recorder) {
    do {
        let re = try NSRegularExpression(pattern: "a")
        r.record("options", re.options.rawValue)
        r.record("count", re.numberOfMatches(in: "banana", range: NSRange(location: 0, length: 6)))
    } catch {
        r.record("threw", true)
    }
}
