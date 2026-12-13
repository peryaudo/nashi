// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingFlags:RawRepresentable.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_MatchingFlags_RawRepresentable(_ r: Recorder) {
    func require<T: RawRepresentable>(_: T.Type) {}
    require(NSRegularExpression.MatchingFlags.self)
    r.record("compiled", true)
}
