// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression:Sendable.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSRegularExpression_Sendable(_ r: Recorder) {
    func require<T: Sendable>(_: T.Type) {}
    require(NSRegularExpression.self)
    r.record("compiled", true)
}
