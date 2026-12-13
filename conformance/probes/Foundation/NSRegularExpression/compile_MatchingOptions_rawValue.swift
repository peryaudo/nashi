// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingOptions.rawValue.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingOptions_rawValue(_ r: Recorder) {
    let path: KeyPath<NSRegularExpression.MatchingOptions, UInt> = \NSRegularExpression.MatchingOptions.rawValue
    _ = path
    r.record("compiled", true)
}
