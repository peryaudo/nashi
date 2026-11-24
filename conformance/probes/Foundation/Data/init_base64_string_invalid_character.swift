// SPDX-License-Identifier: Apache-2.0
// A character outside the alphabet gives nil.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_invalid_character(_ r: Recorder) {
    let d = Data(base64Encoded: "aGVs*G8=")
    r.record("isNil", d == nil)
}
