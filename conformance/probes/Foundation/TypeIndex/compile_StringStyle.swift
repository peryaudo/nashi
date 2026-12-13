// SPDX-License-Identifier: Apache-2.0
// Compile probe of StringStyle: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_StringStyle(_ r: Recorder) {
    let type: Any.Type = StringStyle.self
    _ = type
    r.record("compiled", true)
}
