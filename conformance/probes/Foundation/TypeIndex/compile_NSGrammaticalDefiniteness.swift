// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSGrammaticalDefiniteness: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSGrammaticalDefiniteness(_ r: Recorder) {
    let type: Any.Type = NSGrammaticalDefiniteness.self
    _ = type
    r.record("compiled", true)
}
