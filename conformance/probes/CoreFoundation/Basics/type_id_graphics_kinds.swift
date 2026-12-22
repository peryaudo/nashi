// SPDX-License-Identifier: Apache-2.0
// U18: which Core Graphics kinds share an identifier.
import Foundation
import CoreFoundation
import CoreGraphics
import ProbeKit

func probe_CoreFoundation_Basics_type_id_graphics_kinds(_ r: Recorder) {
    let space = CGColorSpaceCreateDeviceRGB()
    let color = CGColor(colorSpace: space, components: [1, 0, 0, 1])!
    let context = CGContext(data: nil, width: 2, height: 2, bitsPerComponent: 8, bytesPerRow: 0,
                            space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let values: [(String, Any)] = [
        ("object", NSObject()),
        ("data", NSData()),
        ("color", color),
        ("color_other", CGColor(colorSpace: space, components: [0, 1, 0, 1])!),
        ("color_space", space),
        ("context", context),
        ("image", context.makeImage()!),
        ("path", CGPath(rect: CGRect(x: 0, y: 0, width: 2, height: 2), transform: nil)),
        ("provider", CGDataProvider(data: Data([1, 2]) as CFData)!),
        ("gradient", CGGradient(colorsSpace: space, colors: [color, color] as CFArray, locations: nil)!),
    ]
    // For each name, the first name in the list whose identifier it shares.
    let ids = values.map { CFGetTypeID($0.1 as CFTypeRef) }
    for (index, value) in values.enumerated() {
        r.record(value.0, values[ids.firstIndex(of: ids[index])!].0)
    }
}
