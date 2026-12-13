// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression:Equatable.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSRegularExpression_Equatable(_ r: Recorder) {
    func require<T: Equatable>(_: T.Type) {}
    require(NSRegularExpression.self)
    r.record("compiled", true)
}
