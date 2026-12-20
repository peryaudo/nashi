// SPDX-License-Identifier: Apache-2.0
// Pillow quality-100 CMYK JPEG, one constant 8 x 8 block per input.
// First four channel ramps on zero CMYK, then four on the nonzero baseline;
// two equal-CMY ramps at fixed K, then the four original decode fixture colors.
// Levels [0, 23, 47, 71, 95, 119, 143, 167, 191, 215, 239, 255], nonzero baseline (73, 137, 201, 131).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_fern_saffron_hollow(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/7gAOQWRvYmUAZAAAAAAA/9sAQwABAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEB/8AAFAgACAPgBEMRAE0RAFkRAEsRAP/EAB8AAAEFAQEBAQEBAAAAAAAAAAABAgMEBQYHCAkKC//EALUQAAIBAwMCBAMFBQQEAAABfQECAwAEEQUSITFBBhNRYQcicRQygZGhCCNCscEVUtHwJDNicoIJChYXGBkaJSYnKCkqNDU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6g4SFhoeIiYqSk5SVlpeYmZqio6Slpqeoqaqys7S1tre4ubrCw8TFxsfIycrS09TV1tfY2drh4uPk5ebn6Onq8fLz9PX29/j5+v/aAA4EQwBNAFkASwAAPwD+/iv7+K/v4r+/ivkeiiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivn+iiiv9/iiiiivkeiiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivn+iiiv8Af4oooor5Hooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor5/ooor/f4oooor5Hooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor5/or/O3r/G3r++Cvkeiiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivn+iiiv9bCv9Eiiiivkeiiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivn+iiiv7sK/2SKKKK+R6KKK+P6KKK+P6KKK+P6KKK+P6KKK+P6KKK+P6KKK+P6KKK+P6KKK+P6KKK+f6KKK/bCv9Biiiivkeiiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivn+v6SK/0SK/2SK/3+K+R6+R6+R6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+f6+f6+f6K/3+K/3+K/3+K/z56+R6+R6+R6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+f6+f6+f6K/2kK/Riv6MK/wBBiv8AKvr/AEiK+oKK8Hr+N+v9BCiv9miv60K/yN6K/9k=")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
          let sourceSpace = image.colorSpace,
          let destination = CGColorSpace(name: CGColorSpace.sRGB) else {
        r.record("created", false)
        return
    }
    r.record("sourceSpace", sourceSpace.name.map { String(describing: $0) })
    r.record("sourceModel", sourceSpace.model.rawValue)
    let levels = [0, 23, 47, 71, 95, 119, 143, 167, 191, 215, 239, 255]
    let baselines = [[0, 0, 0, 0], [73, 137, 201, 131]]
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
