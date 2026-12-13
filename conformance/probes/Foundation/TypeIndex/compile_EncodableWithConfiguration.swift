// SPDX-License-Identifier: Apache-2.0
// Compile probe of EncodableWithConfiguration: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_EncodableWithConfiguration(_ r: Recorder) {
    func check<T: EncodableWithConfiguration>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
