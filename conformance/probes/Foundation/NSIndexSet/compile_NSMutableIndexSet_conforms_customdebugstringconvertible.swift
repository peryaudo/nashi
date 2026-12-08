// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableIndexSet:CustomDebugStringConvertible: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSMutableIndexSet_conforms_customdebugstringconvertible(_ r: Recorder) {
    func require<T: CustomDebugStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableIndexSet.self))
}
