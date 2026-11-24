// SPDX-License-Identifier: Apache-2.0
// init(bytes:) with an Array.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_array(_ r: Recorder) {
    let a: Array<UInt8> = [1, 2, 3]
    let d = Data(bytes: a)
    r.record("bytes", Array(d))
}
