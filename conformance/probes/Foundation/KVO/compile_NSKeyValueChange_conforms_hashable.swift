// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChange:Hashable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChange_conforms_hashable(_ r: Recorder) {
    func require<T: Hashable>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueChange.self)
    _ = f
    r.record("compiled", true)
}
