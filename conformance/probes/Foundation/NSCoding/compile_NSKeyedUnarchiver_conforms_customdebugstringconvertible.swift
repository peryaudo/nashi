// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver:CustomDebugStringConvertible: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_conforms_customdebugstringconvertible(_ r: Recorder) {
    func require<T: CustomDebugStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSKeyedUnarchiver.self))
}
