// SPDX-License-Identifier: Apache-2.0
// Compile probe of Locale: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Locale(_ r: Recorder) {
    let type: Any.Type = Locale.self
    _ = type
    r.record("compiled", true)
}
