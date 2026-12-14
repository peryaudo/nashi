// SPDX-License-Identifier: Apache-2.0
// Compile probe: ByteCountFormatter conforms to NSCoding.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_conforms_nscoding(_ r: Recorder) {
    func require<T: NSCoding>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(ByteCountFormatter.self))
}
