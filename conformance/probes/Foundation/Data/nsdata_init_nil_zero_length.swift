// SPDX-License-Identifier: Apache-2.0
// Unspecified (N2): a nil pointer with a length of 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_init_nil_zero_length(_ r: Recorder) {
    let n = NSData(bytes: nil, length: 0)
    r.record("length", n.length)
}
