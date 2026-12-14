// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_inverted_cross_plane_followup(_ r: Recorder) {
    let points = [Unicode.Scalar(0x20000)!, Unicode.Scalar(0x2FFFF)!]

    func record(_ set: CharacterSet, stage: String) {
        r.record("\(stage).membership", points.map { set.contains($0) })
        r.record("\(stage).containsA", set.contains("a"))
        let bitmap = set.bitmapRepresentation
        let headers = stride(from: 8192, to: bitmap.count, by: 8193)
        let planeTwo = headers.first { bitmap[$0] == 2 }.map { offset in
            Data(bitmap[(offset + 1)..<(offset + 8193)]).base64EncodedString()
        }
        r.record("\(stage).planeTwoBitmap", planeTwo)
    }

    var set = CharacterSet(charactersIn: "ab").inverted
    set.insert(charactersIn: "\u{1FFFF}\u{20000}")
    record(set, stage: "before")

    set.insert(charactersIn: "a")
    record(set, stage: "after")
}
