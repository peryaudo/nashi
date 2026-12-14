// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_comparison_result_raw(_ r: Recorder) {
    let _: ComparisonResult? = ComparisonResult(rawValue: 0)
    r.record("compiled", true)
}
