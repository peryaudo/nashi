// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of description for infinities and NaNs, signaling ones included.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_description_nonfinite(_ r: Recorder) {
    r.record("infinity", CGFloat.infinity.description)
    r.record("minusInfinity", (-CGFloat.infinity).description)
    r.record("nan", CGFloat.nan.description)
    r.record("minusNan", (-CGFloat.nan).description)
    r.record("signalingNaN", CGFloat.signalingNaN.description)
}
