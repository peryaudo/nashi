// SPDX-License-Identifier: Apache-2.0
// append(_:) adds the other buffer's bytes at the end.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_data_basic(_ r: Recorder) {
    var d = Data([1, 2])
    d.append(Data([3, 4, 5]))
    r.record("bytes", Array(d))
}
