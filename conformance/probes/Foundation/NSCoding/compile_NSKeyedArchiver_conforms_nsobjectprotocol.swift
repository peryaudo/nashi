// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver:NSObjectProtocol: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_conforms_nsobjectprotocol(_ r: Recorder) {
    func require<T: NSObjectProtocol>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSKeyedArchiver.self))
}
