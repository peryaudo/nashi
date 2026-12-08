// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_millisecond_below_second(_ r: Recorder) {
    // Within half a millisecond below a second's end, before and after 2001.
    r.record("beforeReference", Date(timeIntervalSinceReferenceDate: -0.0004).description)
    r.record("afterReference", Date(timeIntervalSinceReferenceDate: 59.9996).description)
}
