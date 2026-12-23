// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_rustic_pylon_stored_strokes(_ r: Recorder) {
    let style: NSUnderlineStyle = [.thick, .patternDash]
    let s = NSAttributedString(string: "k", attributes: [.strikethroughStyle: style.rawValue])
    let value = s.attribute(.strikethroughStyle, at: 0, effectiveRange: nil)
    r.record("int", value as? Int)
    r.record("number", (value as? NSNumber)?.intValue)
    let direct = NSAttributedString(string: "k", attributes: [.strikethroughStyle: style])
    let held = direct.attribute(.strikethroughStyle, at: 0, effectiveRange: nil)
    r.record("heldInt", held as? Int)
    r.record("heldStyle", (held as? NSUnderlineStyle)?.rawValue)
}
