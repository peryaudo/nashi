// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t10_replacingCharacters(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("hello")
    r.record("middle", s.replacingCharacters(in: NSRange(location: 1, length: 3), with: "ipp"))
    r.record("insert_start", s.replacingCharacters(in: NSRange(location: 0, length: 0), with: ">"))
    r.record("append_end", s.replacingCharacters(in: NSRange(location: 5, length: 0), with: "<"))
    r.record("whole_empty", s.replacingCharacters(in: NSRange(location: 0, length: 5), with: ""))
    r.record("longer", s.replacingCharacters(in: NSRange(location: 2, length: 1), with: "LLLL"))
    r.record("shorter", s.replacingCharacters(in: NSRange(location: 1, length: 4), with: "i"))
}
