// SPDX-License-Identifier: Apache-2.0
// R1: NSString "", "abc", "\u{E9}" and an emoji round-tripped: the decoded UTF-16 code units of
// each.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_r1_strings(_ r: Recorder) {
    var out: [[Int]?] = []
    for text in ["", "abc", "\u{E9}", "\u{1F600}"] {
        let data = (try? NSKeyedArchiver.archivedData(withRootObject: NSString(string: text), requiringSecureCoding: true)) ?? Data()
        let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: data)
        out.append(decoded.map { s in (0..<s.length).map { Int(s.character(at: $0)) } })
    }
    r.record("utf16", out)
}
