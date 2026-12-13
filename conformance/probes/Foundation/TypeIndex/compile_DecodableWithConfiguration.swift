// SPDX-License-Identifier: Apache-2.0
// Compile probe of DecodableWithConfiguration: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DecodableWithConfiguration(_ r: Recorder) {
    let type: Any.Type = (any DecodableWithConfiguration).self
    _ = type
    r.record("compiled", true)
}
