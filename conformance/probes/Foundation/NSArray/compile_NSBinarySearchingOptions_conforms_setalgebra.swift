// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSBinarySearchingOptions:SetAlgebra: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSBinarySearchingOptions_conforms_setalgebra(_ r: Recorder) {
    func require<T: SetAlgebra>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSBinarySearchingOptions.self))
}
