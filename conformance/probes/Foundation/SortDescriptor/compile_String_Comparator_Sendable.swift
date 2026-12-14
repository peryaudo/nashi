// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func require<T: Sendable>(_: T.Type) {}

func probe_Foundation_SortDescriptor_compile_String_Comparator_Sendable(_ r: Recorder) {
    require(String.Comparator.self)
    r.record("compiled", true)
}
