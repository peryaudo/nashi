// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSGrammaticalDetermination: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSGrammaticalDetermination(_ r: Recorder) {
    let type: Any.Type = NSGrammaticalDetermination.self
    _ = type
    r.record("compiled", true)
}
