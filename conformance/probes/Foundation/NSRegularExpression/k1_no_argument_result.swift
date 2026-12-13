// SPDX-License-Identifier: Apache-2.0
// K1: whether a result can be made with no argument.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_k1_no_argument_result(_ r: Recorder) {
    let m = NSTextCheckingResult()
    r.record("made", type(of: m) == NSTextCheckingResult.self)
}
