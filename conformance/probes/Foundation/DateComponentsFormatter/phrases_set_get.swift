// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_phrases_set_get(_ r: Recorder) {
    let f = DateComponentsFormatter()
    f.includesApproximationPhrase = true
    r.record("approximation", f.includesApproximationPhrase)
    r.record("remainingUnchanged", f.includesTimeRemainingPhrase)
    f.includesTimeRemainingPhrase = true
    f.includesApproximationPhrase = false
    r.record("approximationOff", f.includesApproximationPhrase)
    r.record("remaining", f.includesTimeRemainingPhrase)
}
