// SPDX-License-Identifier: Apache-2.0
// Linux zlib, 12 x 8 APNG: opaque and translucent backdrop rows, two partial over frames with alphas 0, 1, 127, 128, 254, 255; frame 1 disposed to background or previous.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_apng_partial_disposal_request_order(_ r: Recorder) {
    let files = [
        ("background", "iVBORw0KGgoAAAANSUhEUgAAAAwAAAAICAYAAADN5B7xAAAACGFjVEwAAAADAAAAAM7tusAAAAAaZmNUTAAAAAAAAAAMAAAACAAAAAAAAAAAAAEACgAAGya3gAAAACxJREFUeNpjeLZK+T8pmIFkDaKJV/+TgknXcFLet54UTLqGrebnHUjBJGsAAMrB0AmtYmWyAAAAGmZjVEwAAAABAAAABgAAAAYAAAAAAAAAAQABAAoBAdhYVDYAAAAhZmRBVAAAAAJ42mPQuJPCAMSMQFwPxA1A/A+I/zMMpAQAreREjwagBjkAAAAaZmNUTAAAAAMAAAAGAAAABQAAAAQAAAACAAEACgABvJm1+AAAADFmZEFUAAAABHjaYxDens8AxIxAXA/EDUD8D4j/YxUEKWbAJghSzIBNEKSYAZsgSDEAkJozoLYTg5EAAAAASUVORK5CYII="),
        ("previous", "iVBORw0KGgoAAAANSUhEUgAAAAwAAAAICAYAAADN5B7xAAAACGFjVEwAAAADAAAAAM7tusAAAAAaZmNUTAAAAAAAAAAMAAAACAAAAAAAAAAAAAEACgAAGya3gAAAACxJREFUeNpjeLZK+T8pmIFkDaKJV/+TgknXcFLet54UTLqGrebnHUjBJGsAAMrB0AmtYmWyAAAAGmZjVEwAAAABAAAABgAAAAYAAAAAAAAAAQABAAoCAfN1B/UAAAAhZmRBVAAAAAJ42mPQuJPCAMSMQFwPxA1A/A+I/zMMpAQAreREjwagBjkAAAAaZmNUTAAAAAMAAAAGAAAABQAAAAQAAAACAAEACgABvJm1+AAAADFmZEFUAAAABHjaYxDens8AxIxAXA/EDUD8D4j/YxUEKWbAJghSzIBNEKSYAZsgSDEAkJozoLYTg5EAAAAASUVORK5CYII="),
    ]
    // Each sequence runs on its own source; the image of its last index is recorded.
    let sequences = [[0], [0, 0], [1], [0, 1], [1, 1], [2], [0, 2], [1, 2], [0, 1, 2], [2, 2]]
    for (key, encoded) in files {
        let data = Data(base64Encoded: encoded)!
        for sequence in sequences {
            let label = key + "_" + sequence.map { String($0) }.joined(separator: "_")
            guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
                r.record(label, nil)
                continue
            }
            let images = sequence.map { CGImageSourceCreateImageAtIndex(source, $0, nil) }
            guard let image = images[images.count - 1] else {
                r.record(label, nil)
                continue
            }
            r.record(label + "_layout", [image.width, image.height, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
            guard let provided = image.dataProvider?.data else { r.record(label + "_rows", nil); continue }
            let bytes = Array(provided as Data)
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
