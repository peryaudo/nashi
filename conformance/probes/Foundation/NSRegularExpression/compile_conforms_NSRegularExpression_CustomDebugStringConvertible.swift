// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression:CustomDebugStringConvertible.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSRegularExpression_CustomDebugStringConvertible(_ r: Recorder) {
    func require<T: CustomDebugStringConvertible>(_: T.Type) {}
    require(NSRegularExpression.self)
    r.record("compiled", true)
}
