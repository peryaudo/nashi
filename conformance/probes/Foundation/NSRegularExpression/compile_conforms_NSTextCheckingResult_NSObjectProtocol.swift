// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult:NSObjectProtocol.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSTextCheckingResult_NSObjectProtocol(_ r: Recorder) {
    func require<T: NSObjectProtocol>(_: T.Type) {}
    require(NSTextCheckingResult.self)
    r.record("compiled", true)
}
