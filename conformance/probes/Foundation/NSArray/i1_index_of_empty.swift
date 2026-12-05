// SPDX-License-Identifier: Apache-2.0
// I1: index(of:) on an empty array: whether NSNotFound.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_i1_index_of_empty(_ r: Recorder) {
    r.record("not_found", NSArray().index(of: "a") == NSNotFound)
}
