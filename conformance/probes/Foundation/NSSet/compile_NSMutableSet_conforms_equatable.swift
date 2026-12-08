// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet:Equatable: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_conforms_equatable(_ r: Recorder) {
    func require<T: Equatable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableSet.self))
}
