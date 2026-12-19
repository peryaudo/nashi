// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_indexed_lab_color(_ r: Recorder) {
    let entries: [[UInt8]] = [
        [64, 128, 128],
        [128, 128, 128],
        [192, 128, 128],
        [128, 144, 128],
        [128, 128, 144],
    ]
    var bytes = entries.flatMap { $0 }
    bytes += Array(repeating: 0, count: 1028 - bytes.count)
    guard let source = CGColorSpace(name: CGColorSpace.genericLab) else {
        r.record("baseAvailable", false)
        return
    }
    let result = bytes.withUnsafeBufferPointer {
        CGColorSpace(indexedBaseSpace: source, last: entries.count - 1, colorTable: $0.baseAddress!)
    }
    guard let space = result,
          let destination = CGColorSpace(name: CGColorSpace.sRGB),
          let extended = CGColorSpace(name: CGColorSpace.extendedSRGB) else {
        r.record("available", false)
        return
    }

    for (index, entry) in entries.enumerated() {
        let key = String(index)
        let color = CGColor(colorSpace: space, components: [CGFloat(index), 1])
        let expected: [CGFloat] = [
            CGFloat(entry[0]) * 100 / 255,
            CGFloat(entry[1]) - 128,
            CGFloat(entry[2]) - 128,
            1,
        ]
        let direct = CGColor(colorSpace: source, components: expected)
        r.record(key + ".components", color?.components?.map { Double($0) })
        r.record(key + ".directComponents", direct?.components?.map { Double($0) })
        let converted = color?.converted(to: destination, intent: .defaultIntent, options: nil)
        let directConverted = direct?.converted(to: destination, intent: .defaultIntent, options: nil)
        r.record(key + ".converted", converted?.components?.map { Double($0) }, as: .color)
        r.record(key + ".directConverted", directConverted?.components?.map { Double($0) }, as: .color)
        let extendedColor = color?.converted(to: extended, intent: .defaultIntent, options: nil)
        let extendedDirect = direct?.converted(to: extended, intent: .defaultIntent, options: nil)
        r.record(key + ".extended", extendedColor?.components?.map { Double($0) })
        r.record(key + ".extendedDirect", extendedDirect?.components?.map { Double($0) })
    }
}
