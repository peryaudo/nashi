// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t10_replacingCharacters_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("abcdefg")
    r.record("middle", s.replacingCharacters(in: NSRange(location: 2, length: 2), with: "XY"))
    r.record("insert_start", s.replacingCharacters(in: NSRange(location: 0, length: 0), with: ">"))
    r.record("append_end", s.replacingCharacters(in: NSRange(location: 7, length: 0), with: "<"))
    r.record("whole_empty", s.replacingCharacters(in: NSRange(location: 0, length: 7), with: ""))
    r.record("longer", s.replacingCharacters(in: NSRange(location: 6, length: 1), with: "123"))
    r.record("shorter", s.replacingCharacters(in: NSRange(location: 0, length: 6), with: "z"))
}
