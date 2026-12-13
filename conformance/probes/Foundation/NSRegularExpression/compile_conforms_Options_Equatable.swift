// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options:Equatable.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_Options_Equatable(_ r: Recorder) {
    func require<T: Equatable>(_: T.Type) {}
    require(NSRegularExpression.Options.self)
    r.record("compiled", true)
}
