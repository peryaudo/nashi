// SPDX-License-Identifier: Apache-2.0
// Compile probe: ByteCountFormatter conforms to Equatable.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_conforms_equatable(_ r: Recorder) {
    func require<T: Equatable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(ByteCountFormatter.self))
}
