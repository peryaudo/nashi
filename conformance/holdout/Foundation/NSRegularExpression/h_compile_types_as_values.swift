// SPDX-License-Identifier: Apache-2.0
// Compile: the two classes as metatype values.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_types_as_values(_ r: Recorder) {
    let types: [Any.Type] = [NSRegularExpression.self, NSTextCheckingResult.self]
    _ = types
    r.record("compiled", true)
}
