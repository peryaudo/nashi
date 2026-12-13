// SPDX-License-Identifier: Apache-2.0
// Unspecified (U18): description and debugDescription of NSIndexPath, with any hex address replaced by a token.
import Foundation
import ProbeKit

func nsIndexPathNormalize(_ s: String) -> String {
    var out = ""
    let cs = Array(s)
    var i = 0
    while i < cs.count {
        if cs[i] == "0", i + 2 < cs.count, cs[i + 1] == "x", cs[i + 2].isHexDigit {
            var j = i + 2
            while j < cs.count, cs[j].isHexDigit { j += 1 }
            out += "<addr>"
            i = j
        } else {
            out.append(cs[i])
            i += 1
        }
    }
    return out
}

func probe_Foundation_IndexPath_ns_description_address_normalized(_ r: Recorder) {
    let objs: [NSIndexPath] = [NSIndexPath(), NSIndexPath(index: 0), NSIndexPath(indexes: [1, 2], length: 2), NSIndexPath(indexes: [1, 2, 3], length: 3)]
    r.record("description", objs.map { nsIndexPathNormalize($0.description) })
    r.record("debugDescription", objs.map { nsIndexPathNormalize($0.debugDescription) })
    r.record("hasAddress", objs.map { $0.description != nsIndexPathNormalize($0.description) })
}
