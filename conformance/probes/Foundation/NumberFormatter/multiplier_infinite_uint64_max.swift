// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_infinite_uint64_max(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.multiplier = NSNumber(value: Double.infinity)
    r.record("text", f.string(from: NSNumber(value: UInt64.max)))
    f.multiplier = NSNumber(value: -Double.infinity)
    r.record("negative", f.string(from: NSNumber(value: UInt64.max)))
}
