// SPDX-License-Identifier: Apache-2.0
// Three full RGBA frames, no disposal, source then two over blends. Backdrop rows [(72, 201, 34, 255), (211, 15, 128, 91), (61, 70, 201, 180)], overlay RGB [(121, 42, 199), (203, 129, 17)], alpha columns [2, 31, 85, 126, 130, 170, 253] (shifted one column in final frame).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_meadow_copper_hollow(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAcAAAADCAYAAABfwxXFAAAACGFjVEwAAAADAAAAAM7tusAAAAAaZmNUTAAAAAAAAAAHAAAAAwAAAAAAAAAAAAEACgAAbyWKUgAAAB1JREFUeJxj8Dip9B8XZrjM3xCNCzPYup3cggsDAC6pKYq2Lf6PAAAAGmZjVEwAAAABAAAABwAAAAMAAAAAAAAAAAABAAoAAYNRUBAAAAAjZmRBVAAAAAJ4nGOo1DrOBMTyQBwKxHVA3ATEq4D4LwPZkgBquScKHVblFAAAABpmY1RMAAAAAwAAAAcAAAADAAAAAAAAAAAAAQAKAAFux4P5AAAAI2ZkQVQAAAAEeJxjON0oKA/EoUBcB8RNQLwKiP8CMRMD2ZIAdikl+UUsL7cAAAAASUVORK5CYII=")!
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
