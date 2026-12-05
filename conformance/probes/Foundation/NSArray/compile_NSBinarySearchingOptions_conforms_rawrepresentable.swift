// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSBinarySearchingOptions:RawRepresentable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSBinarySearchingOptions_conforms_rawrepresentable(_ r: Recorder) {
    func require<T: RawRepresentable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSBinarySearchingOptions.self))
}
