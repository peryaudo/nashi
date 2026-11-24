// SPDX-License-Identifier: Apache-2.0
// init(bytes:count:) copies that many bytes from memory.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_count_basic(_ r: Recorder) {
    let source: [UInt8] = [10, 20, 30]
    let d = source.withUnsafeBytes { Data(bytes: $0.baseAddress!, count: 3) }
    r.record("bytes", Array(d))
}
