// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the range views of two equal sets built in
// different ways are equal.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_equal_separately_built(_ r: Recorder) {
    let literal: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var built = IndexSet(integersIn: 1..<5)
    built.insert(integersIn: 7..<10)
    built.insert(13)
    r.record("equal", literal.rangeView == built.rangeView)
}
