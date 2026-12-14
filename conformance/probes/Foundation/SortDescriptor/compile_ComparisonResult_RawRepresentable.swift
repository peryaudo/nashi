// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func require<T: RawRepresentable>(_: T.Type) {}

func probe_Foundation_SortDescriptor_compile_ComparisonResult_RawRepresentable(_ r: Recorder) {
    require(ComparisonResult.self)
    r.record("compiled", true)
}
