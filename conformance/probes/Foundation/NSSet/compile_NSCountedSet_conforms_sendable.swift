// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet:Sendable: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_conforms_sendable(_ r: Recorder) {
    func require<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSCountedSet.self))
}
