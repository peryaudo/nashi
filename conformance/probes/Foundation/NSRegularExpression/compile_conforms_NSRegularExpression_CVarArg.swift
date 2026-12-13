// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression:CVarArg.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSRegularExpression_CVarArg(_ r: Recorder) {
    func require<T: CVarArg>(_: T.Type) {}
    require(NSRegularExpression.self)
    r.record("compiled", true)
}
