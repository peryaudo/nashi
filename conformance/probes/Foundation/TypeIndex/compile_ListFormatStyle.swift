// SPDX-License-Identifier: Apache-2.0
// Compile probe of ListFormatStyle: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ListFormatStyle(_ r: Recorder) {
    let type: Any.Type = ListFormatStyle<StringStyle, [String]>.self
    _ = type
    r.record("compiled", true)
}
