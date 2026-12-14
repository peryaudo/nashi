// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChange:Sendable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueChange_conforms_sendable(_ r: Recorder) {
    func require<T: Sendable>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueChange.self)
    _ = f
    r.record("compiled", true)
}
