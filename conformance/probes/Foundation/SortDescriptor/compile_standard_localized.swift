// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_standard_localized(_ r: Recorder) {
    let _: String.StandardComparator = .localized
    r.record("compiled", true)
}
