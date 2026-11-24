// SPDX-License-Identifier: Apache-2.0
// Appending a buffer to itself doubles it.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_data_self(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.append(d)
    r.record("bytes", Array(d))
}
