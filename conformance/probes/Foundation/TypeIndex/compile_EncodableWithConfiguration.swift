// SPDX-License-Identifier: Apache-2.0
// Compile probe of EncodableWithConfiguration: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_EncodableWithConfiguration(_ r: Recorder) {
    let type: Any.Type = (any EncodableWithConfiguration).self
    _ = type
    r.record("compiled", true)
}
