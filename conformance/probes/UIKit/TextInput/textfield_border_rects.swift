// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_textfield_border_rects(_ r: Recorder) {
    func numbers(_ rect: CGRect) -> [Double] {
        if rect.isNull { return [] }
        return [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].map { (Double($0) * 1_000_000).rounded() / 1_000_000 }
    }
    let styles: [(String, UITextField.BorderStyle)] = [("none", .none), ("line", .line), ("bezel", .bezel), ("roundedRect", .roundedRect)]
    let bounds = [CGRect(x: 0, y: 0, width: 200, height: 34), CGRect(x: 0, y: 0, width: 100, height: 60),
                  CGRect(x: 0, y: 0, width: 300, height: 20), CGRect(x: 0, y: 0, width: 8, height: 8),
                  CGRect.zero, CGRect(x: 13, y: 27, width: 180, height: 44)]
    for (name, style) in styles {
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 34))
        field.borderStyle = style
        r.record(name + "Text", bounds.map { numbers(field.textRect(forBounds: $0)) })
        r.record(name + "Placeholder", bounds.map { numbers(field.placeholderRect(forBounds: $0)) })
    }
}
