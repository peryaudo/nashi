// SPDX-License-Identifier: Apache-2.0
// X3: a chain of deriving members.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_x3_chain_other(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let start = NSURL.fileURL(withPath: "/probe/x", isDirectory: true) as NSURL
    var steps: [String?] = [absText(start)]
    let s1 = start.appendingPathComponent("y", isDirectory: false)
    steps.append(s1?.absoluteString)
    let s2 = s1.flatMap { ($0 as NSURL).appendingPathExtension("txt") }
    steps.append(s2?.absoluteString)
    let s3 = s2.flatMap { ($0 as NSURL).deletingPathExtension }
    steps.append(s3?.absoluteString)
    let s4 = s3.flatMap { ($0 as NSURL).deletingLastPathComponent }
    steps.append(s4?.absoluteString)
    r.record("steps", steps)
    r.record("endIsEqualToStart", s4.map { ($0 as NSURL).isEqual(start) })
}
