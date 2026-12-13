// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingOptions.init(rawValue:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingOptions_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSRegularExpression.MatchingOptions = NSRegularExpression.MatchingOptions.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
