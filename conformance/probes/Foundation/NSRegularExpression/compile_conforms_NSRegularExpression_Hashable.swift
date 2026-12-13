// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression:Hashable.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSRegularExpression_Hashable(_ r: Recorder) {
    func require<T: Hashable>(_: T.Type) {}
    require(NSRegularExpression.self)
    r.record("compiled", true)
}
