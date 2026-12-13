// SPDX-License-Identifier: Apache-2.0
// Compile probe of CodableWithConfiguration: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_CodableWithConfiguration(_ r: Recorder) {
    let type: Any.Type = (any CodableWithConfiguration).self
    _ = type
    r.record("compiled", true)
}
