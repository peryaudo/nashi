// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingFlags.init(rawValue:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingFlags_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSRegularExpression.MatchingFlags = NSRegularExpression.MatchingFlags.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
