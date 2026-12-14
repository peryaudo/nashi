// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_cross_plane_algebra_bmp(_ r: Recorder) {
    let edge = Unicode.Scalar(0x20000)!
    let singleton = CharacterSet(charactersIn: edge...edge)
    var original = CharacterSet(charactersIn: "ab").inverted
    original.insert(charactersIn: "\u{1FFFF}\u{20000}")

    let results = [
        ("before", original),
        ("subtract", original.subtracting(singleton)),
        ("intersection", original.intersection(singleton.inverted)),
    ]
    for (key, set) in results {
        r.record("\(key).bmpMembership", [set.contains("a"), set.contains("c")])
        r.record("\(key).containsEdge", set.contains(edge))
        let bitmap = set.bitmapRepresentation
        let headers = stride(from: 8192, to: bitmap.count, by: 8193)
        r.record("\(key).bmpBitmap", Data(bitmap.prefix(8192)).base64EncodedString())
        r.record("\(key).serializesPlaneThree", headers.contains { bitmap[$0] == 3 })
    }
}
