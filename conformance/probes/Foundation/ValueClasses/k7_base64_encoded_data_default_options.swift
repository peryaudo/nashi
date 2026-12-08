// SPDX-License-Identifier: Apache-2.0
// K7: base64EncodedData(options:) with options left out.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k7_base64_encoded_data_default_options(_ r: Recorder) {
    let f: (NSData) -> Data = { $0.base64EncodedData() }
    _ = f
    r.record("compiled", true)
}
