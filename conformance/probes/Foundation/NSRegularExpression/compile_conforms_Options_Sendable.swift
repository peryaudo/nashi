// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options:Sendable.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_Options_Sendable(_ r: Recorder) {
    func require<T: Sendable>(_: T.Type) {}
    require(NSRegularExpression.Options.self)
    r.record("compiled", true)
}
