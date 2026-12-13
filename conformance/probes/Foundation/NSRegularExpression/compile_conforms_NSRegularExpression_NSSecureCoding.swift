// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression:NSSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSRegularExpression_NSSecureCoding(_ r: Recorder) {
    func require<T: NSSecureCoding>(_: T.Type) {}
    require(NSRegularExpression.self)
    r.record("compiled", true)
}
