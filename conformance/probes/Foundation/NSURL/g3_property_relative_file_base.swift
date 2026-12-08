// SPDX-License-Identifier: Apache-2.0
// G3: the property fileSystemRepresentation. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_g3_property_relative_file_base(_ r: Recorder) {
    func cText(_ p: UnsafePointer<CChar>) -> [Int] {
        var out: [Int] = []
        var i = 0
        while p[i] != 0 && i < 4096 {
            out.append(Int(UInt8(bitPattern: Int8(truncatingIfNeeded: p[i]))))
            i += 1
        }
        return out
    }
    guard let n = NSURL(string: "b", relativeTo: URL(string: "file:///nashi/a/")!) else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("bytes", cText(n.fileSystemRepresentation))
}
