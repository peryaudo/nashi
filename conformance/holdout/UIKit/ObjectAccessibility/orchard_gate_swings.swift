// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor private func dump(_ r: Recorder, _ key: String, _ o: NSObject) {
    r.record(key + ".element", o.isAccessibilityElement)
    r.record(key + ".label", o.accessibilityLabel)
    r.record(key + ".value", o.accessibilityValue)
    r.record(key + ".hint", o.accessibilityHint)
    r.record(key + ".traits", o.accessibilityTraits.rawValue)
    let f = o.accessibilityFrame
    r.record(key + ".frame", [Double(f.origin.x), Double(f.origin.y), Double(f.width), Double(f.height)], as: .geometry)
    let list = o.accessibilityElements
    r.record(key + ".elementsIsNil", list == nil)
    r.record(key + ".elementsCount", list?.count ?? -1)
}

@MainActor
func probe_UIKit_ObjectAccessibility_orchard_gate_swings(_ r: Recorder) {
    let layer = CALayer()
    layer.accessibilityLabel = "Volume"
    layer.accessibilityValue = "40 percent"
    layer.accessibilityHint = "Swipe to adjust"
    layer.accessibilityTraits = [.adjustable, .updatesFrequently]
    layer.accessibilityFrame = CGRect(x: -3, y: 7.25, width: 64, height: 16)
    layer.isAccessibilityElement = true
    dump(r, "written", layer)
    layer.accessibilityValue = nil
    layer.accessibilityHint = ""
    layer.accessibilityTraits = .staticText
    dump(r, "again", layer)
}
