// SPDX-License-Identifier: Apache-2.0
// Compile probe of IntegerParseStrategy: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_IntegerParseStrategy(_ r: Recorder) {
    let type: Any.Type = IntegerParseStrategy<IntegerFormatStyle<Int>>.self
    _ = type
    r.record("compiled", true)
}
