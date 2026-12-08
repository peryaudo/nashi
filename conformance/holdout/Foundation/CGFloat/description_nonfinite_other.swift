// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_description_nonfinite_other(_ r: Recorder) {
    r.record("minusSignalingNaN", (-CGFloat.signalingNaN).description)
    r.record("payloadNaN", CGFloat(nan: 9, signaling: false).description)
}
