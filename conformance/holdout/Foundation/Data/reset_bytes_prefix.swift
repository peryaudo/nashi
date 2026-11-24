// SPDX-License-Identifier: Apache-2.0
// Resetting the first bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_reset_bytes_prefix(_ r: Recorder) {
    var d = Data([9, 9, 9, 9])
    d.resetBytes(in: 0..<1)
    r.record("bytes", Array(d))
}
