// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservingOptions:SetAlgebra: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservingOptions_conforms_setalgebra(_ r: Recorder) {
    func require<T: SetAlgebra>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueObservingOptions.self)
    _ = f
    r.record("compiled", true)
}
