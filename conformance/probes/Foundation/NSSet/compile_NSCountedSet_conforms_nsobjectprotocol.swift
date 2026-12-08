// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet:NSObjectProtocol: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_conforms_nsobjectprotocol(_ r: Recorder) {
    func require<T: NSObjectProtocol>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSCountedSet.self))
}
