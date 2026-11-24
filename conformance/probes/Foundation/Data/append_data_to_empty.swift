// SPDX-License-Identifier: Apache-2.0
// Boundary: appending to an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_data_to_empty(_ r: Recorder) {
    var d = Data()
    d.append(Data([7, 8]))
    r.record("bytes", Array(d))
    r.record("startIndex", d.startIndex)
}
