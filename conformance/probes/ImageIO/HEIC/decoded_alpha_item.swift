// SPDX-License-Identifier: Apache-2.0
// HEIC made on Linux by libheif 1.17.6 and its x265 encoder from the pixels named here:
// 64 x 48, quadrants of RGB (200,40,40), (40,160,60), (50,70,200), (220,200,30), row by row;
// alpha 0 in columns 0-20, 128 in columns 21-41, 255 from column 42, as a separate alpha item.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_HEIC_decoded_alpha_item(_ r: Recorder) {
    let data = Data(base64Encoded: "AAAAHGZ0eXBoZWljAAAAAG1pZjFoZWljbWlhZgAAAqhtZXRhAAAAAAAAACFoZGxyAAAAAAAAAABwaWN0AAAAAAAAAAAAAAAAAAAAAA5waXRtAAAAAAABAAAANGlsb2MAAAAAREAAAgABAAAAAALMAAEAAAAAAAABAQACAAAAAAPNAAEAAAAAAAAB2wAAADhpaW5mAAAAAAACAAAAFWluZmUCAAAAAAEAAGh2YzEAAAAAFWluZmUCAAAAAAIAAGh2YzEAAAAB52lwcnAAAAG/aXBjbwAAAHZodmNDAQNwAAAAAAAAAAAAHvAA/P34+AAADwMgAAEAGEABDAH//wNwAAADAJAAAAMAAAMAHroCQCEAAQAqQgEBA3AAAAMAkAAAAwAAAwAeoCCBBZbq5Ka5uAhoMCAAAAMAIAAAAwAhIgABAAZEAcFzwIkAAAAUaXNwZQAAAAAAAABAAAAAQAAAAChjbGFwAAAAQAAAAAEAAAAwAAAAAQAAAAAAAAAC////8AAAAAIAAAATY29scm5jbHgAAQANAAaAAAAAEHBpeGkAAAAAAwgICAAAAHFodmNDAQQIAAAAAAAAAAAAHvAA/Pz4+AAADwMgAAEAF0ABDAH//wQIAAADAJ/4AAADAAAeugJAIQABACZCAQEECAAAAwCf+AAAAwAAHsCCBBZbq5Ka5sCAAAADAIAAAAMAhCIAAQAGRAHBc8CJAAAAFGlzcGUAAAAAAAAAQAAAAEAAAAAoY2xhcAAAAEAAAAABAAAAMAAAAAEAAAAAAAAAAv////AAAAACAAAADnBpeGkAAAAAAQgAAAAnYXV4QwAAAAB1cm46bXBlZzpoZXZjOjIwMTU6YXV4aWQ6MQAAAAAgaXBtYQAAAAAAAAACAAEFgQKDBAUAAgWGB4gJigAAABppcmVmAAAAAAAAAA5hdXhsAAIAAQABAAAC5G1kYXQAAAD9KAGvBrhkEjP+fP///yRX6H9CgHbqNPvIWOzfrv99+Jrf/+or6gH4dyboWWEb+CrE/tN6y7NX+ayNY0j9/5JgCoyhzqcoPTY2AlafcTsz3YC/9Mx//jZ0BIn6f8M//x1LyLvv7g/+8PXPkHAT3sYL+ay/GokX73ndnx9arh7kCyAbfIxtLyy8g3TJqMwtiFwWu+Qk/a+7WgaFUWgOG0JaEdU7kAcn4X9+VLp+1e6zMXjrnV2ST4TqyEkjVTOXOEZBhIteNXcPqeZmXnYQg9DgwzY/8krmcAp0AYjaQKcc6qLvLsMJMeYv7und8sCm8+/5Ky1+j9Hx9a7f+UMDxwAAAdcoAa4NcOVchiX/ANSRlixz38Xq22M5rv/M/OPt1fOfPrAP0iW7DV4Pon18Q5F7j5bkys9owy4J410oH6p/6Ekt7CiB5QM22kt/Y/DoDpu+Mkt7CiB5QM22kt/Y/DoDlzIKuGhbUeS3i5ed5Bz2VtRBtKc8DvBYddC7o7p9+Odo6z/fp/hI/r6/tu+tCyRq2Qce5y5Gl7RSuv7SpnSZ5Zk4JBuoVRT+5tr1IjCN/kxUa7VTUfWGuwGzgLtTm9bcatlRTkJWoTgHItTut9QFJOC1XnJ86PNJFgEz3m3T5es+/5rT02kfU1MP8DhvvMIkRnAlxEqLWcRCIZ+68eR1lHS42uD1ORZNRtMfsM3g3bgA/+cqIgJwhhYYSOgHy81h6xY5fSX5RDd0LJJc1XeNltHr8aadCiqJFEnyd5kBy+tgaiv3UOIgjwOvvmGGiPbnp7AKhR4NGE1s15SBl/nIj57/Riz/n4m2vhr0M7KHcIMvpoka2biyluqpfEOx2JuBZykkDuTBUcYqSyyUmmrtCUCRHun+YInPSmxVjDaen+11RG5rabIEbLJ5kh6+59WYT7HpfePt8oTdNvuuwhksudAeY40GE4brS2XA9RoGYkhydOSfz42cAIA=")!
    func properties(_ source: CGImageSource, _ index: Int, _ label: String) {
        let found = (CGImageSourceCopyPropertiesAtIndex(source, index, nil) as NSDictionary?) as? [String: Any]
        r.record(label + "_present", found != nil)
        let values = found ?? [:]
        r.record(label + "_width", (values[kCGImagePropertyPixelWidth as String] as? NSNumber)?.intValue)
        r.record(label + "_height", (values[kCGImagePropertyPixelHeight as String] as? NSNumber)?.intValue)
        r.record(label + "_depth", (values[kCGImagePropertyDepth as String] as? NSNumber)?.intValue)
        r.record(label + "_model", values[kCGImagePropertyColorModel as String] as? String)
        r.record(label + "_alpha", (values[kCGImagePropertyHasAlpha as String] as? NSNumber)?.boolValue)
        r.record(label + "_orientation", (values[kCGImagePropertyOrientation as String] as? NSNumber)?.intValue)
        r.record(label + "_profile", values[kCGImagePropertyProfileName as String] as? String)
        r.record(label + "_namedSpace", values[kCGImagePropertyNamedColorSpace as String] as? String)
        r.record(label + "_primary", (values[kCGImagePropertyPrimaryImage as String] as? NSNumber)?.intValue)
    }
    func layout(_ image: CGImage, _ label: String) {
        r.record(label + "_size", [image.width, image.height])
        r.record(label + "_bits", [image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow])
        r.record(label + "_alphaInfo", Int(image.alphaInfo.rawValue))
        r.record(label + "_bitmapInfo", Int(image.bitmapInfo.rawValue))
        r.record(label + "_space", image.colorSpace?.name.map { $0 as String })
        r.record(label + "_spaceModel", image.colorSpace.map { Int($0.model.rawValue) })
    }
    // The image drawn at its own pixel size into premultiplied 8-bit sRGB; points are
    // fractions of the width and height, from the top left.
    func samples(_ image: CGImage, _ label: String, _ points: [(Double, Double)]) {
        let w = image.width, h = image.height
        guard w > 0, h > 0, w <= 256, h <= 256, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                                      space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let memory = context.data else {
            r.record(label + "_drawn", false)
            return
        }
        context.interpolationQuality = .none
        context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        let bytes = memory.assumingMemoryBound(to: UInt8.self)
        r.record(label, points.map { point in
            let x = Int(point.0 * Double(w)), y = Int(point.1 * Double(h))
            return (0..<4).map { Double(bytes[y * w * 4 + x * 4 + $0]) / 255 }
        }, as: .sample)
        withExtendedLifetime(context) {}
    }
    let quadrants = [(0.25, 0.25), (0.75, 0.25), (0.25, 0.75), (0.75, 0.75)]
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    properties(source, 0, "source")
    guard let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
        r.record("decoded", false)
        return
    }
    r.record("decoded", true)
    layout(image, "image")
    samples(image, "samples", [(0.15, 0.25), (0.4, 0.25), (0.6, 0.25), (0.85, 0.25),
                               (0.15, 0.75), (0.4, 0.75), (0.6, 0.75), (0.85, 0.75)])
}
