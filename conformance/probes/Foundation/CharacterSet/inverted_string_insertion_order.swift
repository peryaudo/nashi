// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_inverted_string_insertion_order(_ r: Recorder) {
    let deseret = Unicode.Scalar(0x10400)!
    let emoji = Unicode.Scalar(0x1F600)!
    let receiver = CharacterSet(charactersIn: "ab").inverted
    let inputs = [
        ("deseretFirst", String(deseret) + String(emoji)),
        ("emojiFirst", String(emoji) + String(deseret)),
    ]

    for (order, text) in inputs {
        var result = receiver
        result.insert(charactersIn: text)
        r.record("\(order).membership", [deseret, emoji].map { result.contains($0) })
        let bytes = result.bitmapRepresentation
        let headers = stride(from: 8192, to: bytes.count, by: 8193)
        let planeOne = headers.first { bytes[$0] == 1 }.map { offset in
            Data(bytes[(offset + 1)..<(offset + 8193)]).base64EncodedString()
        }
        r.record("\(order).planeOneBitmap", planeOne)
    }
}
