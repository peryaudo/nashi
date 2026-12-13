// SPDX-License-Identifier: Apache-2.0
// T8: a data stream of 5 bytes read 2, then 2, then 4, then 4: counts, hasBytesAvailable and status after each.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_read_partly(_ r: Recorder) {
    let s = InputStream(data: Data([1, 2, 3, 4, 5]))
    s.open()
    var buf = [UInt8](repeating: 0, count: 4)
    for i in 0..<4 {
        let want = i < 2 ? 2 : 4
        let n = s.read(&buf, maxLength: want)
        r.record("count\(i)", n)
        r.record("bytes\(i)", n > 0 ? buf.prefix(n).map { Int($0) } : [])
        r.record("has\(i)", s.hasBytesAvailable)
        r.record("status\(i)", s.streamStatus.rawValue)
    }
}
