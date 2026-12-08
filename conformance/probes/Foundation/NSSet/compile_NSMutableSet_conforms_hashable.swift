// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet:Hashable: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_conforms_hashable(_ r: Recorder) {
    func require<T: Hashable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableSet.self))
}
