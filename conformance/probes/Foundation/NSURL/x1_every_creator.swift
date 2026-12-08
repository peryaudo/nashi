// SPDX-License-Identifier: Apache-2.0
// X1: one input through every creator.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_x1_every_creator(_ r: Recorder) {
    func parts(_ n: NSURL, _ p: String) {
        let absolute: String? = n.absoluteString
        r.record(p + "scheme", n.scheme)
        r.record(p + "user", n.user)
        r.record(p + "password", n.password)
        r.record(p + "host", n.host)
        r.record(p + "port", n.port?.intValue)
        r.record(p + "path", n.path)
        r.record(p + "query", n.query)
        r.record(p + "fragment", n.fragment)
        r.record(p + "relativePath", n.relativePath)
        r.record(p + "absoluteString", absolute)
        r.record(p + "lastPathComponent", n.lastPathComponent)
        r.record(p + "pathExtension", n.pathExtension)
        r.record(p + "pathComponents", n.pathComponents)
        r.record(p + "resourceSpecifier", n.resourceSpecifier)
    }
    let text = "http://example.com/a%20b/c?d#e"
    let all: [NSURL] = [
        NSURL(string: text)!,
        NSURL(string: text, relativeTo: nil)!,
        NSURL(string: text, encodingInvalidCharacters: false)!,
        NSURL(dataRepresentation: Data(text.utf8), relativeTo: nil),
        URL(string: text)! as NSURL,
    ]
    var equal: [Bool] = []
    for i in 0..<all.count {
        for j in 0..<all.count where i < j {
            equal.append(all[i].isEqual(all[j]))
        }
    }
    r.record("pairwiseEqual", equal)
    r.record("setCount", Set(all).count)
    parts(all[0], "")
}
