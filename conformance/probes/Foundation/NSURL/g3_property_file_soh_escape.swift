// SPDX-License-Identifier: Apache-2.0
// G3: the property fileSystemRepresentation of file:///nashi/a%01b, the nearest input to %00. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_g3_property_file_soh_escape(_ r: Recorder) {
    func cText(_ p: UnsafePointer<CChar>) -> [Int] {
        var out: [Int] = []
        var i = 0
        while p[i] != 0 && i < 4096 {
            out.append(Int(UInt8(bitPattern: Int8(truncatingIfNeeded: p[i]))))
            i += 1
        }
        return out
    }
    guard let n = NSURL(string: "file:///nashi/a%01b") else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("bytes", cText(n.fileSystemRepresentation))
}
