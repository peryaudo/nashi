// SPDX-License-Identifier: Apache-2.0
// S8: an NSRange setter given a same-size, differently named struct.
import Foundation
import ProbeKit

private struct Words {
    var first: UInt64
    var second: UInt64
}

private final class Holder: NSObject {
    @objc var v = NSRange(location: 7, length: 9)
}

func probe_Foundation_KVC_s8_foreign_words_to_range(_ r: Recorder) {
    let o = Holder()
    var words = Words(first: 13, second: 21)
    let boxed = NSValue(bytes: &words, objCType: "{Words=QQ}")
    o.setValue(boxed, forKey: "v")
    r.record("location", o.v.location)
    r.record("length", o.v.length)
}
