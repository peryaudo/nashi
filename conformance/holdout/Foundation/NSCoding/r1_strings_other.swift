// SPDX-License-Identifier: Apache-2.0
// R1: as the public probe r1_strings, with "x y", "\u{E9}t\u{E9}", a CJK letter and a flag emoji.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_r1_strings_other(_ r: Recorder) {
    var out: [[Int]?] = []
    for text in ["x y", "\u{E9}t\u{E9}", "\u{6F22}", "\u{1F1EF}\u{1F1F5}"] {
        let data = (try? NSKeyedArchiver.archivedData(withRootObject: NSString(string: text), requiringSecureCoding: true)) ?? Data()
        let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: data)
        out.append(decoded.map { s in (0..<s.length).map { Int(s.character(at: $0)) } })
    }
    r.record("utf16", out)
}
