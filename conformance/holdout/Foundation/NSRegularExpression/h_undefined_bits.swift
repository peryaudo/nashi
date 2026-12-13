// SPDX-License-Identifier: Apache-2.0
// An option bit no constant names.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_undefined_bits(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: "b", options: NSRegularExpression.Options(rawValue: 1 << 12)) else { r.record("created", false); return }
    r.record("raw", re.options.rawValue)
}
