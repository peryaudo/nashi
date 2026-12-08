// SPDX-License-Identifier: Apache-2.0
// E7: underestimatedCount of an empty set.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_e7_underestimated_empty(_ r: Recorder) {
    r.record("value", NSSet().underestimatedCount)
}
