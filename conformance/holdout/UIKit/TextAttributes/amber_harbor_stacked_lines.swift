// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_amber_harbor_stacked_lines(_ r: Recorder) {
    let union: NSUnderlineStyle = [.double, .patternDashDotDot]
    r.record("raw", union.rawValue)
    r.record("single", union.contains(.single))
    r.record("thick", union.contains(.thick))
    r.record("dash", union.contains(.patternDash))
    r.record("trimmed", union.subtracting(.patternDot).rawValue)
    r.record("toggled", union.symmetricDifference([.thick, .byWord]).rawValue)
}
