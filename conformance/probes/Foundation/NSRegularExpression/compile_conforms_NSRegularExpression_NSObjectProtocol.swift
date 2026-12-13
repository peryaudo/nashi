// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression:NSObjectProtocol.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSRegularExpression_NSObjectProtocol(_ r: Recorder) {
    func require<T: NSObjectProtocol>(_: T.Type) {}
    require(NSRegularExpression.self)
    r.record("compiled", true)
}
