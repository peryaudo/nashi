// SPDX-License-Identifier: Apache-2.0
// Bytes outside the alphabet give nil.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_data_invalid(_ r: Recorder) {
    let d = Data(base64Encoded: Data("aGVs*G8=".utf8))
    r.record("isNil", d == nil)
}
