// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_type_ComparableComparator(_ r: Recorder) {
    _ = ComparableComparator<Int>.self
    r.record("compiled", true)
}
