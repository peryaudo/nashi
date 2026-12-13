// SPDX-License-Identifier: Apache-2.0
// Compile: NSRegularExpression.Options through generic requirements.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_options_generic(_ r: Recorder) {
    func require<T: OptionSet & Sendable & BitwiseCopyable>(_: T.Type) {}
    require(NSRegularExpression.Options.self)
    let empty: NSRegularExpression.Options = []
    _ = empty
    r.record("compiled", true)
}
