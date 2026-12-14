// SPDX-License-Identifier: Apache-2.0
// Compile probe: ByteCountFormatter conforms to CustomStringConvertible.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_conforms_customstringconvertible(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(ByteCountFormatter.self))
}
