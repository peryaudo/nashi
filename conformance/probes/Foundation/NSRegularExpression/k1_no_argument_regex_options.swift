// SPDX-License-Identifier: Apache-2.0
// K1: the options of an expression made with no argument.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_k1_no_argument_regex_options(_ r: Recorder) {
    r.record("options", NSRegularExpression().options.rawValue)
}
