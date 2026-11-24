// SPDX-License-Identifier: Apache-2.0
// The description of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_description_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    r.record("description", d[2..<5].description)
}
