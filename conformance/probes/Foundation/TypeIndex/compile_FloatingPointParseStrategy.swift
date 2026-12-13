// SPDX-License-Identifier: Apache-2.0
// Compile probe of FloatingPointParseStrategy: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_FloatingPointParseStrategy(_ r: Recorder) {
    let type: Any.Type = FloatingPointParseStrategy<FloatingPointFormatStyle<Double>>.self
    _ = type
    r.record("compiled", true)
}
