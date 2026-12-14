// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func require<T: Hashable>(_: T.Type) {}

func probe_Foundation_SortDescriptor_compile_ComparableComparator_Hashable(_ r: Recorder) {
    require(ComparableComparator<Int>.self)
    r.record("compiled", true)
}
