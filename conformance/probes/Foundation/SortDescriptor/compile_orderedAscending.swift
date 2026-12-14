// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_orderedAscending(_ r: Recorder) {
    let _: ComparisonResult = .orderedAscending
    r.record("compiled", true)
}
