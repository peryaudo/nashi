// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingFlags:ExpressibleByArrayLiteral.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_MatchingFlags_ExpressibleByArrayLiteral(_ r: Recorder) {
    func require<T: ExpressibleByArrayLiteral>(_: T.Type) {}
    require(NSRegularExpression.MatchingFlags.self)
    r.record("compiled", true)
}
