// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_tab_copy(_ r: Recorder) {
    let t = NSTextTab(textAlignment: .right, location: 33,
                      options: [.columnTerminators: CharacterSet(charactersIn: ".")])
    let c = t.copy() as! NSTextTab
    r.record("same", c === t)
    r.record("equal", c == t)
    r.record("location", c.location)
    r.record("alignment", c.alignment.rawValue)
    r.record("optionCount", c.options.count)
    let z = t.copy(with: nil) as! NSTextTab
    r.record("zoneEqual", z == t)
}
