// SPDX-License-Identifier: Apache-2.0
// G3: the decoded path of file:///nashi/a%00b, one step short of fileSystemRepresentation. Bounds the ended case g3_property_file_nul_escape.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_g3_property_file_nul_escape_path(_ r: Recorder) {
    guard let n = NSURL(string: "file:///nashi/a%00b") else {
        r.record("unwrapped_n", false)
        return
    }
    let p: String? = n.path
    r.record("path_isNil", p == nil)
    r.record("path_utf8", p.map { Array($0.utf8).map { Int($0) } })
}
