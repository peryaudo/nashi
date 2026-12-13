// SPDX-License-Identifier: Apache-2.0
// Compile probe of ParseableFormatStyle: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ParseableFormatStyle(_ r: Recorder) {
    let type: Any.Type = (any ParseableFormatStyle).self
    _ = type
    r.record("compiled", true)
}
