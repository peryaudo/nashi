// SPDX-License-Identifier: Apache-2.0
// Interaction: the generic resetBytes(in:) of MutableDataProtocol with a closed range.
import Foundation
import ProbeKit

func probe_Foundation_Data_reset_bytes_generic_closed_range(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d.resetBytes(in: 1...3)
    r.record("bytes", Array(d))
}
