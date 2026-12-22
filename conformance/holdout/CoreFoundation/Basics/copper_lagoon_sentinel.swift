// SPDX-License-Identifier: Apache-2.0
// Identifiers of paths made in other ways.
import Foundation
import CoreFoundation
import CoreGraphics
import ProbeKit

func probe_CoreFoundation_Basics_copper_lagoon_sentinel(_ r: Recorder) {
    let oval = CGPath(ellipseIn: CGRect(x: 0, y: 0, width: 8, height: 5), transform: nil)
    let drawn = CGMutablePath()
    drawn.move(to: CGPoint(x: 3, y: 4))
    drawn.addLine(to: CGPoint(x: 9, y: 4))
    r.record("oval_and_drawn", CFGetTypeID(oval as CFTypeRef) == CFGetTypeID(drawn as CFTypeRef))
    r.record("oval_and_its_copy", CFGetTypeID(oval as CFTypeRef) == CFGetTypeID(oval.mutableCopy()! as CFTypeRef))
}
