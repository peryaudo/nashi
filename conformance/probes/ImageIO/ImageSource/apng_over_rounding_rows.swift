// SPDX-License-Identifier: Apache-2.0
// Three full RGBA frames, no disposal, source then two over blends. Backdrop rows [(21, 97, 213, 255), (201, 31, 77, 255), (43, 163, 89, 127), (181, 55, 207, 64), (0, 0, 0, 0)], overlay RGB [(213, 77, 35), (19, 183, 111)], alpha columns [0, 1, 63, 127, 128, 129, 191, 254, 255] (shifted one column in final frame).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_apng_over_rounding_rows(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAkAAAAFCAYAAACXU8ZrAAAACGFjVEwAAAADAAAAAM7tusAAAAAaZmNUTAAAAAAAAAAJAAAABQAAAAAAAAAAAAEACgAA2aJINgAAACZJREFUeJxjEE28+p8QZjgp7/ufEGbQXhxZTwgzbDU/70AIMxADAJhnSRjN17WcAAAAGmZjVEwAAAABAAAACQAAAAUAAAAAAAAAAAABAAoAATXWknQAAAApZmRBVAAAAAJ4nGO46qvMAMSMQGwPxPVA3ADEjUC8H4j/AfF/hkGoCAA75E+OxetjyAAAABpmY1RMAAAAAwAAAAkAAAAFAAAAAAAAAAAAAQAKAAHYQEGdAAAAKWZkQVQAAAAEeJxjEN6ezwjE9kBcD8QNQNwIxPuB+B8Q/wdiBoZBqAgAoeNNcn41SwEAAAAASUVORK5CYII=")!
    for order in [[0, 1, 2], [2, 1, 0]] {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            r.record("created", false)
            return
        }
        for index in order {
            let label = "order_\(order[0])_frame_\(index)"
            guard let image = CGImageSourceCreateImageAtIndex(source, index, nil) else {
                r.record(label, nil)
                continue
            }
            r.record(label + "_layout", [image.width, image.height, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
            guard let data = image.dataProvider?.data else { r.record(label + "_rows", nil); continue }
            let bytes = Array(data as Data)
            let rowLength = (image.width * image.bitsPerPixel + 7) / 8
            guard rowLength <= image.bytesPerRow, bytes.count >= image.bytesPerRow * (image.height - 1) + rowLength else {
                r.record(label + "_rows", nil)
                continue
            }
            r.record(label + "_rows", (0..<image.height).map { y in
                let start = y * image.bytesPerRow
                return Array(bytes[start..<(start + rowLength)])
            })
        }
    }
}
