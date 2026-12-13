// SPDX-License-Identifier: Apache-2.0
// Compile: constants of NSRegularExpression.Options.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_options_constants(_ r: Recorder) {
    let set: NSRegularExpression.Options = [.ignoreMetacharacters, .anchorsMatchLines]
    _ = set.rawValue
    r.record("compiled", true)
}
