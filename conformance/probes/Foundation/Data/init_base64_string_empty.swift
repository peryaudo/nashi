// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the empty string is valid Base-64.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_empty(_ r: Recorder) {
    let d = Data(base64Encoded: "")
    r.record("isNil", d == nil)
    r.record("count", d?.count)
}
