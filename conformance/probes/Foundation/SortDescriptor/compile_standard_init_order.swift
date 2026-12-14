// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_standard_init_order(_ r: Recorder) {
    let _: String.StandardComparator = .init(.lexical, order: .reverse)
    r.record("compiled", true)
}
