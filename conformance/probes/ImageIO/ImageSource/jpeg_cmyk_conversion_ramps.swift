// SPDX-License-Identifier: Apache-2.0
// Pillow quality-100 CMYK JPEG, one constant 8 x 8 block per input.
// First four channel ramps on zero CMYK, then four on the nonzero baseline;
// two equal-CMY ramps at fixed K, then the four original decode fixture colors.
// Levels [0, 16, 32, 48, 64, 80, 96, 112, 128, 144, 160, 176, 192, 208, 224, 240, 255], nonzero baseline (48, 112, 176, 96).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_jpeg_cmyk_conversion_ramps(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/7gAOQWRvYmUAZAAAAAAA/9sAQwABAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEB/8AAFAgACAVwBEMRAE0RAFkRAEsRAP/EAB8AAAEFAQEBAQEBAAAAAAAAAAABAgMEBQYHCAkKC//EALUQAAIBAwMCBAMFBQQEAAABfQECAwAEEQUSITFBBhNRYQcicRQygZGhCCNCscEVUtHwJDNicoIJChYXGBkaJSYnKCkqNDU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6g4SFhoeIiYqSk5SVlpeYmZqio6Slpqeoqaqys7S1tre4ubrCw8TFxsfIycrS09TV1tfY2drh4uPk5ebn6Onq8fLz9PX29/j5+v/aAA4EQwBNAFkASwAAPwD+/iv7+K/v4r+/ivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivB6KKK/3+KKKKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK8Hooor/f4oooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooorweiiiv9/iiiiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivB6K/h/r/J/r/T4r5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooorweiiiv8AZ4r+4Ciiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivB6KKK/0eK/1gKKKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK8Hooor+niv7AKKKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK8Hr9gK/uAr/WAr/f4r5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/orwevB68Hor/f4r/f4r/f4r+P+vn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivB68Hrweiv9pCv0Yr+jCv7AK/yr6/0iK+oKK8Hr+N+v9BCiv8AZor+tCv8jeiv/9k=")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
          let sourceSpace = image.colorSpace,
          let destination = CGColorSpace(name: CGColorSpace.sRGB) else {
        r.record("created", false)
        return
    }
    r.record("sourceSpace", sourceSpace.name.map { String(describing: $0) })
    r.record("sourceModel", sourceSpace.model.rawValue)
    let levels = [0, 16, 32, 48, 64, 80, 96, 112, 128, 144, 160, 176, 192, 208, 224, 240, 255]
    let baselines = [[0, 0, 0, 0], [48, 112, 176, 96]]
    var inputs: [[Int]] = []
    for baseline in baselines {
        for channel in 0..<4 {
            for level in levels {
                var color = baseline
                color[channel] = level
                inputs.append(color)
            }
        }
    }
    for black in [0, baselines[1][3]] {
        for level in levels {
            inputs.append([level, level, level, black])
        }
    }
    inputs += [[45, 220, 185, 0], [215, 75, 165, 0], [230, 175, 35, 0], [25, 85, 220, 0]]
    r.record("inputs", inputs)
    for (index, color) in inputs.enumerated() {
        let components = color.map { CGFloat($0) / 255 } + [1]
        let original = CGColor(colorSpace: sourceSpace, components: components)
        let converted = original?.converted(to: destination, intent: .defaultIntent, options: nil)
        r.record("rgb_\(index)", converted?.components?.map { Double($0) }, as: .color)
    }
}
