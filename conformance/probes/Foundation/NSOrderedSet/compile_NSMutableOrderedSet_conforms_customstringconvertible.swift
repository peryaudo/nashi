// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_conforms_customstringconvertible: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_conforms_customstringconvertible(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableOrderedSet.self))
}
