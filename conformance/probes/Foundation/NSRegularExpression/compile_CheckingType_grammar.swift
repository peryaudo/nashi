// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.grammar.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_grammar(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.grammar
    _ = value
    r.record("compiled", true)
}
