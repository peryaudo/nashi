// SPDX-License-Identifier: Apache-2.0
// Compile probe: ByteCountFormatter conforms to NSCopying.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_conforms_nscopying(_ r: Recorder) {
    func require<T: NSCopying>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(ByteCountFormatter.self))
}
