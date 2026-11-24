// SPDX-License-Identifier: Apache-2.0
// Boundary: a single character cannot encode a byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_one_character(_ r: Recorder) {
    let d = Data(base64Encoded: "a")
    r.record("isNil", d == nil)
    r.record("count", d?.count)
}
