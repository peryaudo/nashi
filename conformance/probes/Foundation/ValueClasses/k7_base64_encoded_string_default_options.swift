// SPDX-License-Identifier: Apache-2.0
// K7: base64EncodedString(options:) with options left out.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k7_base64_encoded_string_default_options(_ r: Recorder) {
    let f: (NSData) -> String = { $0.base64EncodedString() }
    _ = f
    r.record("compiled", true)
}
