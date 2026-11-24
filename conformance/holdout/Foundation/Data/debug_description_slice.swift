// SPDX-License-Identifier: Apache-2.0
// The debugDescription of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_debug_description_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    r.record("debugDescription", d[1..<4].debugDescription)
}
