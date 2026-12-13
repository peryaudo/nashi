// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingFlags:Sendable.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_MatchingFlags_Sendable(_ r: Recorder) {
    func require<T: Sendable>(_: T.Type) {}
    require(NSRegularExpression.MatchingFlags.self)
    r.record("compiled", true)
}
