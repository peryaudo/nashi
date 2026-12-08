// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.SearchOptions:BitwiseCopyable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_SearchOptions_conforms_bitwisecopyable(_ r: Recorder) {
    func require<T: BitwiseCopyable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSData.SearchOptions.self))
}
