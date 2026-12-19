// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_plover_beyond_dunes(_ r: Recorder) {
    let sourceSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearGray" as CFString)
    r.record("sourceName", sourceSpace?.name as String?)
    guard let source = sourceSpace else { return }
    let destination = CGColor(gray: 0.4, alpha: 1).colorSpace!
    r.record("destinationName", destination.name as String?)
    let values: [CGFloat] = [0.0007, 0.0018, 0.00195, 0.00196, 0.0021, 0.009, 0.13, 0.37, 0.82]
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: [value, 0.62])!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".space", converted?.colorSpace?.name as String?)
        r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".output", converted?.components?.map { Double($0) })
    }
}
