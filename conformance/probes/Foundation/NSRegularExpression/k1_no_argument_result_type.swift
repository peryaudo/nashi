// SPDX-License-Identifier: Apache-2.0
// K1: the type of a result made with no argument.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_k1_no_argument_result_type(_ r: Recorder) {
    r.record("type", NSTextCheckingResult().resultType.rawValue)
}
