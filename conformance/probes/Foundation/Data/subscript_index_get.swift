// SPDX-License-Identifier: Apache-2.0
// The index subscript reads one byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_index_get(_ r: Recorder) {
    let d = Data([10, 20, 30])
    r.record("byte", d[1])
}
