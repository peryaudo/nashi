// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_infinite_uint64_small(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.multiplier = NSNumber(value: Double.infinity)
    r.record("one", f.string(from: NSNumber(value: UInt64(1))))
    r.record("zero", f.string(from: NSNumber(value: UInt64(0))))
}
