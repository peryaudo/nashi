// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChangeKey:RawRepresentable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChangeKey_conforms_rawrepresentable(_ r: Recorder) {
    func require<T: RawRepresentable>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueChangeKey.self)
    _ = f
    r.record("compiled", true)
}
