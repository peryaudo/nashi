// SPDX-License-Identifier: Apache-2.0
// Compile probe: ByteCountFormatter conforms to CustomDebugStringConvertible.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_conforms_customdebugstringconvertible(_ r: Recorder) {
    func require<T: CustomDebugStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(ByteCountFormatter.self))
}
