// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservingOptions:OptionSet: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservingOptions_conforms_optionset(_ r: Recorder) {
    func require<T: OptionSet>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueObservingOptions.self)
    _ = f
    r.record("compiled", true)
}
