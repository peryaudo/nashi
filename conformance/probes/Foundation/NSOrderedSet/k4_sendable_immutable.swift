// SPDX-License-Identifier: Apache-2.0
// K4: whether NSOrderedSet satisfies a Sendable requirement.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k4_sendable_immutable(_ r: Recorder) {
    func require<T: Sendable>(_ type: T.Type) -> Bool { true }
    _ = require(NSOrderedSet.self)
    r.record("compiled", true)
}
