// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression:CustomStringConvertible.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSRegularExpression_CustomStringConvertible(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_: T.Type) {}
    require(NSRegularExpression.self)
    r.record("compiled", true)
}
