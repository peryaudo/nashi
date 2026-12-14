// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_comparable_init_order(_ r: Recorder) {
    let _: ComparableComparator<Int> = .init(order: .reverse)
    r.record("compiled", true)
}
