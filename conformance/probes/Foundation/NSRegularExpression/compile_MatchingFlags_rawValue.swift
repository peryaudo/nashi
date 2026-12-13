// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingFlags.rawValue.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingFlags_rawValue(_ r: Recorder) {
    let path: KeyPath<NSRegularExpression.MatchingFlags, UInt> = \NSRegularExpression.MatchingFlags.rawValue
    _ = path
    r.record("compiled", true)
}
