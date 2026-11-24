// SPDX-License-Identifier: Apache-2.0
// The debugDescription of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_debug_description_of_slice(_ r: Recorder) {
    let d = Data([9, 8, 7, 6])
    r.record("debugDescription", d[2...].debugDescription)
}
