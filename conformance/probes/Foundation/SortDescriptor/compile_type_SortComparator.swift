// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_type_SortComparator(_ r: Recorder) {
    _ = (any SortComparator<Int>).self
    r.record("compiled", true)
}
