// SPDX-License-Identifier: Apache-2.0
// G1: count of an empty array.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_g1_count_empty(_ r: Recorder) {
    r.record("count", NSArray().count)
}
