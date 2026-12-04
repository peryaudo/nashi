// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.DecodingFailurePolicy:RawRepresentable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_DecodingFailurePolicy_conforms_rawrepresentable(_ r: Recorder) {
    func require<T: RawRepresentable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSCoder.DecodingFailurePolicy.self))
}
