// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChangeKey:Hashable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChangeKey_conforms_hashable(_ r: Recorder) {
    func require<T: Hashable>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueChangeKey.self)
    _ = f
    r.record("compiled", true)
}
