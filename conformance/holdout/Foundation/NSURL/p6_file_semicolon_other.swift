// SPDX-License-Identifier: Apache-2.0
// P6: parameterString and the semicolon.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p6_file_semicolon_other(_ r: Recorder) {
    guard let n = NSURL(string: "file:///probe/x.tar;y=z") else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("parameterString_isNil", n.parameterString == nil)
    r.record("parameterString", n.parameterString)
    r.record("path", n.path)
    r.record("pathExtension", n.pathExtension)
    r.record("lastPathComponent", n.lastPathComponent)
    r.record("pathComponents", n.pathComponents)
}
