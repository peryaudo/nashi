// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_inverted_adjacent_insertion_order(_ r: Recorder) {
    let lower = Unicode.Scalar(0x1F600)!
    let upper = Unicode.Scalar(0x1F601)!
    let receiver = CharacterSet(charactersIn: "ab").inverted
    let inputs = [
        ("increasing", String(lower) + String(upper)),
        ("decreasing", String(upper) + String(lower)),
    ]

    for (order, text) in inputs {
        var result = receiver
        result.insert(charactersIn: text)
        r.record("\(order).membership", [lower, upper].map { result.contains($0) })
        let bytes = result.bitmapRepresentation
        let headers = stride(from: 8192, to: bytes.count, by: 8193)
        let planeOne = headers.first { bytes[$0] == 1 }.map { offset in
            Data(bytes[(offset + 1)..<(offset + 8193)]).base64EncodedString()
        }
        r.record("\(order).planeOneBitmap", planeOne)
    }
}
