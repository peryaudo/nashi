// SPDX-License-Identifier: Apache-2.0
// K4: whether the metatype of NSOrderedSet satisfies SendableMetatype.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k4_sendablemetatype_immutable(_ r: Recorder) {
    func require<T: SendableMetatype>(_ type: T.Type) -> Bool { true }
    _ = require(NSOrderedSet.self)
    r.record("compiled", true)
}
