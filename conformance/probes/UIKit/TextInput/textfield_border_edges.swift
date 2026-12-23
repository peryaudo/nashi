// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class RightHalfField: UITextField {
    override func textRect(forBounds bounds: CGRect) -> CGRect {
        CGRect(x: bounds.midX, y: bounds.minY, width: bounds.width / 2, height: bounds.height)
    }
}

@MainActor
func probe_UIKit_TextInput_textfield_border_edges(_ r: Recorder) {
    func numbers(_ rect: CGRect) -> [Double] {
        if rect.isNull { return [] }
        return [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].map { (Double($0) * 1_000_000).rounded() / 1_000_000 }
    }
    let styles: [(String, UITextField.BorderStyle)] = [("line", .line), ("bezel", .bezel), ("roundedRect", .roundedRect)]
    for (name, style) in styles {
        r.record(name + "RawValue", style.rawValue)
    }
    for raw in -1...4 {
        let made = UITextField.BorderStyle(rawValue: raw)
        r.record("initIsNil_\(raw)", made == nil)
        if let made { r.record("initRawValue_\(raw)", made.rawValue) }
    }
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 34))
    field.borderStyle = .bezel
    field.placeholder = "Hint"
    let low = [1, 3, 4, 5].map { CGRect(x: 0, y: 0, width: 100, height: $0) }
    r.record("lowBezelText", low.map { numbers(field.textRect(forBounds: $0)) })
    r.record("lowBezelPlaceholder", low.map { numbers(field.placeholderRect(forBounds: $0)) })
    let bounds = [CGRect(x: 0, y: 0, width: 200, height: 34), CGRect(x: 13, y: 27, width: 180, height: 44)]
    for (name, style) in [("none", UITextField.BorderStyle.none)] + styles {
        let halved = RightHalfField(frame: CGRect(x: 0, y: 0, width: 200, height: 34))
        halved.borderStyle = style
        halved.placeholder = "Hint"
        r.record(name + "OverriddenPlaceholder", bounds.map { numbers(halved.placeholderRect(forBounds: $0)) })
    }
}
