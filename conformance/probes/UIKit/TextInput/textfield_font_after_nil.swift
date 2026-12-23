// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_textfield_font_after_nil(_ r: Recorder) {
    func describe(_ font: UIFont?) -> [String] {
        guard let font else { return ["nil"] }
        return [font.fontName, String(Int((font.pointSize * 1000).rounded()))]
    }
    let fresh = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 34))
    fresh.font = nil
    r.record("freshAfterNil", describe(fresh.font))
    let assigned = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 34))
    assigned.font = UIFont.boldSystemFont(ofSize: 30)
    r.record("assigned", describe(assigned.font))
    assigned.font = nil
    r.record("assignedAfterNil", describe(assigned.font))
}
