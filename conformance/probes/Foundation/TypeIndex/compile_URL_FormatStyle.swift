// SPDX-License-Identifier: Apache-2.0
// Compile probe of URL.FormatStyle: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URL_FormatStyle(_ r: Recorder) {
    let type: Any.Type = URL.FormatStyle.self
    _ = type
    r.record("compiled", true)
}
