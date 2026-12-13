// SPDX-License-Identifier: Apache-2.0
// The empty pattern on another string.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_empty_pattern(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: "") else { r.record("created", false); return }
    r.record("count", re.numberOfMatches(in: "xy", range: NSRange(location: 0, length: 2)))
}
