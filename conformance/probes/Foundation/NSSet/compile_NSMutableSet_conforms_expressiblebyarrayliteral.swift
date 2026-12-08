// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet:ExpressibleByArrayLiteral: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_conforms_expressiblebyarrayliteral(_ r: Recorder) {
    func require<T: ExpressibleByArrayLiteral>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableSet.self))
}
