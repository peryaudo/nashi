// SPDX-License-Identifier: Apache-2.0
// K1: what an expression made with no argument reads.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_k1_no_argument_regex(_ r: Recorder) {
    let re = NSRegularExpression()
    r.record("pattern", re.pattern)
    r.record("groups", re.numberOfCaptureGroups)
}
