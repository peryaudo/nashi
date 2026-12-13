// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression:NSCoding.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSRegularExpression_NSCoding(_ r: Recorder) {
    func require<T: NSCoding>(_: T.Type) {}
    require(NSRegularExpression.self)
    r.record("compiled", true)
}
