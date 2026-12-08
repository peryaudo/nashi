// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet:CustomStringConvertible: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_conforms_customstringconvertible(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSIndexSet.self))
}
