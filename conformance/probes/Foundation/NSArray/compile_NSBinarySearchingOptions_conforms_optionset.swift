// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSBinarySearchingOptions:OptionSet: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSBinarySearchingOptions_conforms_optionset(_ r: Recorder) {
    func require<T: OptionSet>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSBinarySearchingOptions.self))
}
