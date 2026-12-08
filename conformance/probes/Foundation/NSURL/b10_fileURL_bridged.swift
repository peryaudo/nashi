// SPDX-License-Identifier: Apache-2.0
// B10: the URL a class method returns, bridged back to NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b10_fileURL_bridged(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let first = NSURL.fileURL(withPath: "/nashi/a", isDirectory: false) as NSURL
    let second = NSURL.fileURL(withPath: "/nashi/a", isDirectory: false) as NSURL
    r.record("same", first === second)
    r.record("isEqual", first.isEqual(second))
    r.record("absoluteString", absText(first))
}
