// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSNull:NSObjectProtocol: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSNull_conforms_nsobjectprotocol(_ r: Recorder) {
    func require<T: NSObjectProtocol>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSNull.self))
}
