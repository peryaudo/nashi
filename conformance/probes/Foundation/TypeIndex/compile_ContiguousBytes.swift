// SPDX-License-Identifier: Apache-2.0
// Compile probe of ContiguousBytes: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ContiguousBytes(_ r: Recorder) {
    func check<T: ContiguousBytes>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
