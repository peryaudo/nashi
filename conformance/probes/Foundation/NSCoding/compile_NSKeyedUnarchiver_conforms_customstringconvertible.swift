// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver:CustomStringConvertible: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_conforms_customstringconvertible(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSKeyedUnarchiver.self))
}
