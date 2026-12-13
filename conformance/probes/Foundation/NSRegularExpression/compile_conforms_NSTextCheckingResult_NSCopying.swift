// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult:NSCopying.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSTextCheckingResult_NSCopying(_ r: Recorder) {
    func require<T: NSCopying>(_: T.Type) {}
    require(NSTextCheckingResult.self)
    r.record("compiled", true)
}
