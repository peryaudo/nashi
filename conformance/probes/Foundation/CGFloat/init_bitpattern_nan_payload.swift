// SPDX-License-Identifier: Apache-2.0
// NaN bit patterns: quiet and signaling, payload kept.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_init_bitpattern_nan_payload(_ r: Recorder) {
    let q = CGFloat(bitPattern: 0x7FF8_0000_0000_0001)
    let s = CGFloat(bitPattern: 0x7FF0_0000_0000_0001)
    r.record("quietIsNaN", q.isNaN)
    r.record("quietIsSignaling", q.isSignalingNaN)
    r.record("quietBits", q.bitPattern)
    r.record("signalingIsNaN", s.isNaN)
    r.record("signalingIsSignaling", s.isSignalingNaN)
    r.record("signalingBits", s.bitPattern)
}
