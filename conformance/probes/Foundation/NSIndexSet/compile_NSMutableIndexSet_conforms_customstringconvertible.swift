// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableIndexSet:CustomStringConvertible: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSMutableIndexSet_conforms_customstringconvertible(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableIndexSet.self))
}
