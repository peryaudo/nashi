// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSGrammaticalPronounType: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSGrammaticalPronounType(_ r: Recorder) {
    let type: Any.Type = NSGrammaticalPronounType.self
    _ = type
    r.record("compiled", true)
}
