// SPDX-License-Identifier: Apache-2.0
// Compile probe: ByteCountFormatter conforms to NSObjectProtocol.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_conforms_nsobjectprotocol(_ r: Recorder) {
    func require<T: NSObjectProtocol>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(ByteCountFormatter.self))
}
