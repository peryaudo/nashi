// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func require<T: Codable>(_: T.Type) {}

func probe_Foundation_SortDescriptor_compile_SortOrder_Codable(_ r: Recorder) {
    require(SortOrder.self)
    r.record("compiled", true)
}
