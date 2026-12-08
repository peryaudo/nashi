// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_init_nan_signaling_other(_ r: Recorder) {
    let q = CGFloat(nan: 0, signaling: false)
    let s = CGFloat(nan: 1, signaling: true)
    r.record("quietBits", q.bitPattern)
    r.record("signalingIsSignaling", s.isSignalingNaN)
    r.record("signalingBits", s.bitPattern)
}
