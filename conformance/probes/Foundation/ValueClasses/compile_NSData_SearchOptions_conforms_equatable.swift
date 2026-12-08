// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.SearchOptions:Equatable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_SearchOptions_conforms_equatable(_ r: Recorder) {
    func require<T: Equatable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSData.SearchOptions.self))
}
