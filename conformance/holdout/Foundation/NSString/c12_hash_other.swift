// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c12_hash_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let lit: NSString = "w\u{F6}rld"
    let chars: [UInt16] = Array("w\u{F6}rld".utf16)
    let fromChars = NSString(characters: chars, length: chars.count)
    let mutable = NSMutableString(string: "w\u{F6}")
    mutable.append("rld")
    let copied = mutable.copy() as! NSString
    r.record("equal_hashes", [lit.hash == fromChars.hash, lit.hash == mutable.hash, lit.hash == copied.hash])
    r.record("spellings_equal_hash", ns("\u{C5}").hash == ns("A\u{30A}").hash)
    let long = String(repeating: "0123456789", count: 20)
    var changed = Array(long.utf16)
    changed[150] = 0x5A
    let other = NSString(characters: changed, length: changed.count)
    r.record("long_one_change_equal_hash", ns(long).hash == other.hash)
}
