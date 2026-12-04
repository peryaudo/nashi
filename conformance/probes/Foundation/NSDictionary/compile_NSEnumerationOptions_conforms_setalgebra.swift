// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerationOptions:SetAlgebra: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerationOptions_conforms_setalgebra(_ r: Recorder) {
    func require<T: SetAlgebra>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSEnumerationOptions.self))
}
