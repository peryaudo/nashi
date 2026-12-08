// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.EnumerationOptions:SetAlgebra: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_EnumerationOptions_conforms_setalgebra(_ r: Recorder) {
    func require<T: SetAlgebra>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSAttributedString.EnumerationOptions.self))
}
