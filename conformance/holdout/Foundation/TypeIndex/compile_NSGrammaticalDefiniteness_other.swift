// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSGrammaticalDefiniteness as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSGrammaticalDefiniteness_other(_ r: Recorder) {
    let type: Any.Type = NSGrammaticalDefiniteness.self
    r.record("isType", type == type)
}
