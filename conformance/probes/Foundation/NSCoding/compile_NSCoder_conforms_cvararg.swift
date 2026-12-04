// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder:CVarArg: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_conforms_cvararg(_ r: Recorder) {
    func require<T: CVarArg>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSCoder.self))
}
