// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_underline_union_members(_ r: Recorder) {
    let union: NSUnderlineStyle = [.single, .patternDot, .byWord]
    r.record("raw", union.rawValue)
    r.record("single", union.contains(.single))
    r.record("thick", union.contains(.thick))
    r.record("double", union.contains(.double))
    r.record("dot", union.contains(.patternDot))
    r.record("dash", union.contains(.patternDash))
    r.record("dashDot", union.contains(.patternDashDot))
    r.record("byWord", union.contains(.byWord))
}
