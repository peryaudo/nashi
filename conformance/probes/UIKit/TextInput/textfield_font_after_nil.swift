// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_textfield_font_after_nil(_ r: Recorder) {
    func size(_ font: UIFont?) -> Double {
        Double(font?.pointSize ?? -1)
    }
    let body = UIFont.preferredFont(forTextStyle: .body)
    let fresh = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 34))
    fresh.font = nil
    r.record("freshAfterNilSize", size(fresh.font))
    r.record("freshAfterNilIsBody", fresh.font == body)
    let assigned = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 34))
    let bold = UIFont.boldSystemFont(ofSize: 30)
    assigned.font = bold
    r.record("assignedSize", size(assigned.font))
    r.record("assignedIsAssigned", assigned.font == bold)
    assigned.font = nil
    r.record("assignedAfterNilSize", size(assigned.font))
    r.record("assignedAfterNilIsBody", assigned.font == body)
}
