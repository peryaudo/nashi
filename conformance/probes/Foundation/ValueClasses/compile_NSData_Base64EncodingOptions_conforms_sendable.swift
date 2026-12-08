// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.Base64EncodingOptions:Sendable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_Base64EncodingOptions_conforms_sendable(_ r: Recorder) {
    func require<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSData.Base64EncodingOptions.self))
}
