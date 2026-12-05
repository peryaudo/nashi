// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of two empty arrays.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_q1_both_empty(_ r: Recorder) {
    r.record("equal", NSArray().isEqual(to: []))
}
