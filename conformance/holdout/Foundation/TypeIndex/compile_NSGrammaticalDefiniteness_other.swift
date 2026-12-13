// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSGrammaticalDefiniteness through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSGrammaticalDefiniteness_other(_ r: Recorder) {
    r.record("name", String(describing: NSGrammaticalDefiniteness.self))
}
