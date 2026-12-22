// SPDX-License-Identifier: Apache-2.0
// Identifiers of other color, space and image instances.
import Foundation
import CoreFoundation
import CoreGraphics
import ProbeKit

func probe_CoreFoundation_Basics_juniper_beacon_stonemason(_ r: Recorder) {
    let gray = CGColorSpaceCreateDeviceGray()
    let context = CGContext(data: nil, width: 3, height: 5, bitsPerComponent: 8, bytesPerRow: 0,
                            space: gray, bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    let values: [(String, Any)] = [
        ("picture", context.makeImage()!),
        ("canvas", context),
        ("shade", CGColor(colorSpace: gray, components: [0.5, 1])!),
        ("gamut", gray),
        ("other_gamut", CGColorSpace(name: CGColorSpace.sRGB)!),
        ("outline", CGMutablePath()),
    ]
    // For each name, the first name in the list whose identifier it shares.
    let ids = values.map { CFGetTypeID($0.1 as CFTypeRef) }
    for (index, value) in values.enumerated() {
        r.record(value.0, values[ids.firstIndex(of: ids[index])!].0)
    }
}
