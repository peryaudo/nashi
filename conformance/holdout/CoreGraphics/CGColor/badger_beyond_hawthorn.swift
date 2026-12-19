// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_badger_beyond_hawthorn(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let destinationSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)
    r.record("destinationName", destinationSpace?.name as String?)
    guard let destination = destinationSpace else { return }
    var magnitudes: [CGFloat] = [5e13, 9e15, 1.12e16, 1.15e16, 1.195e16, 1.25e16, 3e16, 1e20, 2e38, 1e39]
    let anchors: [Float] = [1.1348349420568576e16, 1.197252e16]
    for anchor in anchors {
        magnitudes += [CGFloat(anchor.nextDown), CGFloat(anchor), CGFloat(anchor.nextUp)]
    }
    magnitudes.append(.infinity)
    let values = magnitudes.flatMap { [$0, -$0] }
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: [0.35, value, 0.64, 0.45])!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".present", converted != nil)
        r.record(key + ".space", converted?.colorSpace?.name as String?)
        r.record(key + ".classification", converted?.components?.map { component -> String in
            if component.isNaN { return "nan" }
            if component == .infinity { return "infinity" }
            if component == -.infinity { return "-infinity" }
            return "finite"
        })
        r.record(key + ".finiteValues", converted?.components?.map { $0.isFinite ? Double($0) : nil })
        r.record(key + ".finiteBits", converted?.components?.map { $0.isFinite ? String(Double($0).bitPattern, radix: 16) : nil })
    }
}
