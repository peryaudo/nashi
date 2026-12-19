// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_indexed_lab_color(_ r: Recorder) {
    var bytes: [UInt8] = []
    for index in 0..<1028 {
        let value: Int = index * 37 + 17
        bytes.append(UInt8(value % 256))
    }
    let candidate: CGColorSpace? = CGColorSpace(name: CGColorSpace.genericLab)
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
    let color: CGColor? = CGColor(colorSpace: space, components: [1, 1])
    r.record("components", color?.components?.map { Double($0) })
    r.record("converted", color?.converted(to: destination, intent: CGColorRenderingIntent.defaultIntent, options: nil)?.components?.map { Double($0) }, as: .color)
}
