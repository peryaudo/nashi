// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_sequence_compare(_ r: Recorder) {
    let _: ComparisonResult = [ComparableComparator<Int>()].compare(1, 2)
    r.record("compiled", true)
}
