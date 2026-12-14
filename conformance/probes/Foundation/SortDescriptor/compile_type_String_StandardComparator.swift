// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_type_String_StandardComparator(_ r: Recorder) {
    _ = String.StandardComparator.self
    r.record("compiled", true)
}
