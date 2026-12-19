// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_frosty_grove_lantern(_ r: Recorder) {
    var bytes = (0..<(4 * 257)).map { UInt8(($0 * 37 + 93) % 256) }
    let candidate: CGColorSpace? = CGColorSpace(name: CGColorSpace.sRGB)
    guard let source = candidate else {
        r.record("baseAvailable", false)
        return
    }
    let result = bytes.withUnsafeBufferPointer {
        CGColorSpace(indexedBaseSpace: source, last: 2, colorTable: $0.baseAddress!)
    }
    guard let space = result, let destination = CGColorSpace(name: CGColorSpace.sRGB) else {
        r.record("available", false)
        return
    }
    let color = CGColor(colorSpace: space, components: [1.25, 1])
    r.record("components", color?.components?.map { Double($0) })
    r.record("converted", color?.converted(to: destination, intent: .defaultIntent, options: nil)?.components?.map { Double($0) }, as: .color)
}
