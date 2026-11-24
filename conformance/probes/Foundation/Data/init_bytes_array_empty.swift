// SPDX-License-Identifier: Apache-2.0
// Boundary: init(bytes:) with an empty Array.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_array_empty(_ r: Recorder) {
    let a: Array<UInt8> = []
    let d = Data(bytes: a)
    r.record("count", d.count)
}
