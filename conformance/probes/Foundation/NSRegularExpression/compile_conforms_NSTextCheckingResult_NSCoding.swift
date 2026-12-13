// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult:NSCoding.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSTextCheckingResult_NSCoding(_ r: Recorder) {
    func require<T: NSCoding>(_: T.Type) {}
    require(NSTextCheckingResult.self)
    r.record("compiled", true)
}
