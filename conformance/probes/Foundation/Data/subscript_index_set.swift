// SPDX-License-Identifier: Apache-2.0
// The index subscript writes one byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_index_set(_ r: Recorder) {
    var d = Data([10, 20, 30])
    d[1] = 99
    r.record("bytes", Array(d))
}
