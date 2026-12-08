// SPDX-License-Identifier: Apache-2.0
// T5: the values of NSPropertyListErrorMinimum and NSPropertyListErrorMaximum.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t5_range_bounds(_ r: Recorder) {
    r.record("minimum", NSPropertyListErrorMinimum)
    r.record("maximum", NSPropertyListErrorMaximum)
}
