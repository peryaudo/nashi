// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_orderedDescending(_ r: Recorder) {
    let _: ComparisonResult = .orderedDescending
    r.record("compiled", true)
}
