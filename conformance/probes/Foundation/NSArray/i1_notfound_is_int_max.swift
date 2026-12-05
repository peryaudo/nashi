// SPDX-License-Identifier: Apache-2.0
// I1: whether NSNotFound equals Int.max.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_i1_notfound_is_int_max(_ r: Recorder) {
    r.record("equal", NSNotFound == Int.max)
}
