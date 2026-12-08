// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet:SendableMetatype: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_conforms_sendablemetatype(_ r: Recorder) {
    func require<T: SendableMetatype>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSCountedSet.self))
}
