// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_standard_localizedStandard(_ r: Recorder) {
    let _: String.StandardComparator = .localizedStandard
    r.record("compiled", true)
}
