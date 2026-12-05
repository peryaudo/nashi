// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray:CustomReflectable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_conforms_customreflectable(_ r: Recorder) {
    func require<T: CustomReflectable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSArray.self))
}
