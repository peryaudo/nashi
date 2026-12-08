// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.Base64DecodingOptions:SendableMetatype: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_Base64DecodingOptions_conforms_sendablemetatype(_ r: Recorder) {
    func require<T: SendableMetatype>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSData.Base64DecodingOptions.self))
}
