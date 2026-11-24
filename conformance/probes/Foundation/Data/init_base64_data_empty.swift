// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty Data as Base-64 input.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_data_empty(_ r: Recorder) {
    let d = Data(base64Encoded: Data())
    r.record("isNil", d == nil)
    r.record("count", d?.count)
}
