// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_bitmap_layout_7(_ r: Recorder) {
    let set: CharacterSet = CharacterSet(charactersIn: "\u{20000}\u{1F600}")
    let bytes = set.bitmapRepresentation
    r.record("length", bytes.count)
    r.record("planes", stride(from: 8192, to: bytes.count, by: 8193).map { Int(bytes[$0]) })
    r.record("referenceMatches", (set as NSCharacterSet).bitmapRepresentation == bytes)
    if bytes.count <= 16385 {
        r.record("bytes", bytes.map(Int.init))
    }
}
