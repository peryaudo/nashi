// SPDX-License-Identifier: Apache-2.0
// Compile probe of DiscreteFormatStyle: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DiscreteFormatStyle(_ r: Recorder) {
    let type: Any.Type = (any DiscreteFormatStyle).self
    _ = type
    r.record("compiled", true)
}
