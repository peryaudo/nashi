// SPDX-License-Identifier: Apache-2.0
// Unspecified (U34): String(describing:) of a bridged NSIndexPath against a constructed one, addresses normalized.
import Foundation
import ProbeKit

func nsIndexPathBridgeNormalize(_ s: String) -> String {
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

func probe_Foundation_IndexPath_ns_description_bridged_vs_constructed(_ r: Recorder) {
    let paths: [IndexPath] = [[], [0], [1, 2], [1, 2, 3]]
    let bridged: [NSIndexPath] = paths.map { $0 as NSIndexPath }
    let built: [NSIndexPath] = [NSIndexPath(), NSIndexPath(index: 0), NSIndexPath(indexes: [1, 2], length: 2), NSIndexPath(indexes: [1, 2, 3], length: 3)]
    let b = bridged.map { nsIndexPathBridgeNormalize(String(describing: $0)) }
    let c = built.map { nsIndexPathBridgeNormalize(String(describing: $0)) }
    r.record("bridged", b)
    r.record("constructed", c)
    r.record("identical", zip(b, c).map { $0 == $1 })
    r.record("bridgedDebug", bridged.map { nsIndexPathBridgeNormalize($0.debugDescription) })
}
