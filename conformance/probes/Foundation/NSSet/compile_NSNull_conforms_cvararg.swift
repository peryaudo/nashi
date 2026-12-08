// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSNull:CVarArg: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSNull_conforms_cvararg(_ r: Recorder) {
    func require<T: CVarArg>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSNull.self))
}
