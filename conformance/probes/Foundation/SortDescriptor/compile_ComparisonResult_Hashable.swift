// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func require<T: Hashable>(_: T.Type) {}

func probe_Foundation_SortDescriptor_compile_ComparisonResult_Hashable(_ r: Recorder) {
    require(ComparisonResult.self)
    r.record("compiled", true)
}
