// SPDX-License-Identifier: Apache-2.0
// The bit patterns of the static constants.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_constants_bit_patterns(_ r: Recorder) {
    r.record("nan", CGFloat.nan.bitPattern)
    r.record("signalingNaN", CGFloat.signalingNaN.bitPattern)
    r.record("infinity", CGFloat.infinity.bitPattern)
    r.record("greatestFiniteMagnitude", CGFloat.greatestFiniteMagnitude.bitPattern)
    r.record("pi", CGFloat.pi.bitPattern)
    r.record("leastNormalMagnitude", CGFloat.leastNormalMagnitude.bitPattern)
    r.record("leastNonzeroMagnitude", CGFloat.leastNonzeroMagnitude.bitPattern)
}
