// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet:SendableMetatype: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_conforms_sendablemetatype(_ r: Recorder) {
    func require<T: SendableMetatype>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableSet.self))
}
