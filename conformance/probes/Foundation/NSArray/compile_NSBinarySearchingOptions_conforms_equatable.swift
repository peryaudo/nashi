// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSBinarySearchingOptions:Equatable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSBinarySearchingOptions_conforms_equatable(_ r: Recorder) {
    func require<T: Equatable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSBinarySearchingOptions.self))
}
