// SPDX-License-Identifier: Apache-2.0
// init(nan:signaling:) with a payload.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_init_nan_signaling(_ r: Recorder) {
    let q = CGFloat(nan: 5, signaling: false)
    let s = CGFloat(nan: 5, signaling: true)
    r.record("quietIsNaN", q.isNaN)
    r.record("quietIsSignaling", q.isSignalingNaN)
    r.record("quietBits", q.bitPattern)
    r.record("signalingIsNaN", s.isNaN)
    r.record("signalingIsSignaling", s.isSignalingNaN)
    r.record("signalingBits", s.bitPattern)
}
