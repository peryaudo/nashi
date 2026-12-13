// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSGrammaticalPerson: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSGrammaticalPerson(_ r: Recorder) {
    let type: Any.Type = NSGrammaticalPerson.self
    _ = type
    r.record("compiled", true)
}
