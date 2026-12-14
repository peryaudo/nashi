// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func require<T: Hashable>(_: T.Type) {}

func probe_Foundation_SortDescriptor_compile_String_StandardComparator_Hashable(_ r: Recorder) {
    require(String.StandardComparator.self)
    r.record("compiled", true)
}
