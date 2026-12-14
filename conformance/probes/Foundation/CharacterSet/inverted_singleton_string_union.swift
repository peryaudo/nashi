// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_inverted_singleton_string_union(_ r: Recorder) {
    let deseret = Unicode.Scalar(0x10400)!
    let emoji = Unicode.Scalar(0x1F600)!
    let right = CharacterSet(charactersIn: String(deseret) + String(emoji))

    var bitmap = Data(repeating: 0, count: 16385)
    bitmap[8192] = 1
    bitmap[8193 + 0x0400 / 8] = 1 << (0x0400 % 8)
    let singletons = [
        ("range", CharacterSet(charactersIn: deseret...deseret)),
        ("bitmap", CharacterSet(bitmapRepresentation: bitmap)),
    ]

    for (construction, singleton) in singletons {
        let inverted = singleton.inverted
        var mutated = inverted
        mutated.formUnion(right)
        for (operation, result) in [("union", inverted.union(right)), ("formUnion", mutated)] {
            let key = "\(construction).\(operation)"
            r.record("\(key).membership", [deseret, emoji].map { result.contains($0) })
            let bytes = result.bitmapRepresentation
            let headers = stride(from: 8192, to: bytes.count, by: 8193)
            let planeOne = headers.first { bytes[$0] == 1 }.map { offset in
                Data(bytes[(offset + 1)..<(offset + 8193)]).base64EncodedString()
            }
            r.record("\(key).planeOneBitmap", planeOne)
        }
    }
}
