// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueSetMutationKind:Hashable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueSetMutationKind_conforms_hashable(_ r: Recorder) {
    func require<T: Hashable>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueSetMutationKind.self)
    _ = f
    r.record("compiled", true)
}
