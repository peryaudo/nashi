// SPDX-License-Identifier: Apache-2.0
// Boundary: appending an empty Data changes nothing.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_data_empty(_ r: Recorder) {
    var d = Data([1, 2])
    d.append(Data())
    r.record("bytes", Array(d))
}
