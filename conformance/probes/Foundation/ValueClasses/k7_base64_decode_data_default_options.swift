// SPDX-License-Identifier: Apache-2.0
// K7: init(base64Encoded:options:) taking a Data with options left out.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k7_base64_decode_data_default_options(_ r: Recorder) {
    let f: (Data) -> NSData? = { NSData(base64Encoded: $0) }
    _ = f
    r.record("compiled", true)
}
