// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservedChange:Sendable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservedChange_conforms_sendable(_ r: Recorder) {
    func require<T: Sendable>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueObservedChange<Int>.self)
    _ = f
    r.record("compiled", true)
}
