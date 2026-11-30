// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a12_extremes_double(_ r: Recorder) {
    let big = NSNumber(value: Double.greatestFiniteMagnitude).doubleValue
    let small = NSNumber(value: Double.leastNonzeroMagnitude).doubleValue
    r.record("greatestBits", String(big.bitPattern, radix: 16))
    r.record("leastBits", String(small.bitPattern, radix: 16))
}
