// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingOptions:ExpressibleByArrayLiteral.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_MatchingOptions_ExpressibleByArrayLiteral(_ r: Recorder) {
    func require<T: ExpressibleByArrayLiteral>(_: T.Type) {}
    require(NSRegularExpression.MatchingOptions.self)
    r.record("compiled", true)
}
