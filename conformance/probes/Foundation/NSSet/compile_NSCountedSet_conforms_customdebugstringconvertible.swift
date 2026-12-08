// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet:CustomDebugStringConvertible: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_conforms_customdebugstringconvertible(_ r: Recorder) {
    func require<T: CustomDebugStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSCountedSet.self))
}
