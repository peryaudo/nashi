// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression:NSCopying.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSRegularExpression_NSCopying(_ r: Recorder) {
    func require<T: NSCopying>(_: T.Type) {}
    require(NSRegularExpression.self)
    r.record("compiled", true)
}
