// SPDX-License-Identifier: Apache-2.0
// Compile probe: ByteCountFormatter conforms to Hashable.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_conforms_hashable(_ r: Recorder) {
    func require<T: Hashable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(ByteCountFormatter.self))
}
