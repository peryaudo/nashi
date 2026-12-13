// SPDX-License-Identifier: Apache-2.0
// Compile probe of IntegerFormatStyle: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_IntegerFormatStyle(_ r: Recorder) {
    let type: Any.Type = IntegerFormatStyle<Int>.self
    _ = type
    r.record("compiled", true)
}
