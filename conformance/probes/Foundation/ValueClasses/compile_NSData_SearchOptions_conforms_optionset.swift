// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.SearchOptions:OptionSet: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_SearchOptions_conforms_optionset(_ r: Recorder) {
    func require<T: OptionSet>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSData.SearchOptions.self))
}
