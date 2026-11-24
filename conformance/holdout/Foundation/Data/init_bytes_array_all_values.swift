// SPDX-License-Identifier: Apache-2.0
// init(bytes:) with all 256 byte values keeps them in order.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_array_all_values(_ r: Recorder) {
    let a: Array<UInt8> = (0...255).map { UInt8($0) }
    let d = Data(bytes: a)
    r.record("count", d.count)
    r.record("inOrder", d.enumerated().allSatisfy { Int($0.element) == $0.offset })
}
