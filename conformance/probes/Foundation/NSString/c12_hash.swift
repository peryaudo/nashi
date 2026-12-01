// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c12_hash(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let lit: NSString = "hello"
    let chars: [UInt16] = Array("hello".utf16)
    let fromChars = NSString(characters: chars, length: chars.count)
    let mutable = NSMutableString(string: "hel")
    mutable.append("lo")
    let copied = mutable.copy() as! NSString
    r.record("equal_hashes", [lit.hash == fromChars.hash, lit.hash == mutable.hash, lit.hash == copied.hash])
    r.record("spellings_equal_hash", ns("\u{E9}").hash == ns("e\u{301}").hash)
    let long = String(repeating: "abcdefghij", count: 20)
    var changed = Array(long.utf16)
    changed[100] = 0x5A
    let other = NSString(characters: changed, length: changed.count)
    r.record("long_one_change_equal_hash", ns(long).hash == other.hash)
}
