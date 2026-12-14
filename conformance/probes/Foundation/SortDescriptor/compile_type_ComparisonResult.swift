// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_type_ComparisonResult(_ r: Recorder) {
    _ = ComparisonResult.self
    r.record("compiled", true)
}
