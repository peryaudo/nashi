// SPDX-License-Identifier: Apache-2.0
// Linux zlib, 33 x 24 gray PNG: impulse rows, alternating rows and a mixed pattern. Row records exclude stride padding.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_subsample_png_gray_mixed_rows(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAACEAAAAYCAAAAABR+svWAAABR0lEQVR42mNoIAQYqKPiP4SFi2KgljsYMNQjMYgw4wMXAchASAHXsDIjwFZLnOXjvdM7lk6qz4l0M1bg/fX8ysF1sztKk/xtNMWYPzBsXb9y8dzpE7tb6yuLc9MTo0P9PZ1tzQ21VeUlhXnZGX9/ZZBS1NA3s3XxDopMSM8rrWnumjhj/rK1W3YfOnnh+r2nbz7/YqifvHz3+cffueWN3aPzm6ev3n/5+W9+ZXPv+OL22esPX3/9n+EJq5p7Rueq02949fwLJm66/EXULLxi5q7bf2Tt4hsWHnrMwuBZvvQyo35s987nos6F88/+1gxv3fyQ3zZ75vGvyoH1a29zMqx7qRI/66qAd9vBP+ZFa18ox828wu/VeuC3WeGa50qxMy7zMQhHL35tXH2YO3j2Y+3i3czek28rZ2/+7dx9WTp59Wfr5tPCADIVh78+IDDxAAAAAElFTkSuQmCC")!
    for factor in [2, 4, 8] {
        let label = "factor_\(factor)"
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, [kCGImageSourceSubsampleFactor: factor] as CFDictionary) else {
            r.record(label, nil)
            continue
        }
        r.record(label + "_layout", [image.width, image.height, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
        r.record(label + "_model", image.colorSpace?.model.rawValue)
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
