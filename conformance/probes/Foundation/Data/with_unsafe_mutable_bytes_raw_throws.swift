// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether bytes written before the closure throws stay written.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_mutable_bytes_raw_throws(_ r: Recorder) {
    struct Refused: Error {}
    var d = Data([1, 2, 3])
    var caught = false
    do {
        try d.withUnsafeMutableBytes { (b: UnsafeMutableRawBufferPointer) throws(Refused) -> Void in
            b[0] = 9
            throw Refused()
        }
    } catch {
        caught = true
    }
    r.record("caught", caught)
    r.record("bytes", Array(d))
}
