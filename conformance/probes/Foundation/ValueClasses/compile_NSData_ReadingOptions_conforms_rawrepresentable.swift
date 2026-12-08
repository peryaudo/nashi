// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.ReadingOptions:RawRepresentable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_ReadingOptions_conforms_rawrepresentable(_ r: Recorder) {
    func require<T: RawRepresentable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSData.ReadingOptions.self))
}
