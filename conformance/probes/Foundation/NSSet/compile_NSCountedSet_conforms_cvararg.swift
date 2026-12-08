// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet:CVarArg: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_conforms_cvararg(_ r: Recorder) {
    func require<T: CVarArg>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSCountedSet.self))
}
