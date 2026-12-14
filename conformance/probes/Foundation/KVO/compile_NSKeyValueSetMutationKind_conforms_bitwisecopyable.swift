// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueSetMutationKind:BitwiseCopyable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueSetMutationKind_conforms_bitwisecopyable(_ r: Recorder) {
    func require<T: BitwiseCopyable>(_ t: T.Type) -> Bool { true }
    let f = require(NSKeyValueSetMutationKind.self)
    _ = f
    r.record("compiled", true)
}
