// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_textfield_content_rects(_ r: Recorder) {
    func numbers(_ rect: CGRect) -> [Double] {
        if rect.isNull { return [] }
        return [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].map { (Double($0) * 1_000_000).rounded() / 1_000_000 }
    }
    let styles: [(String, UITextField.BorderStyle)] = [("none", .none), ("line", .line), ("bezel", .bezel), ("roundedRect", .roundedRect)]
    let bounds = [CGRect(x: 0, y: 0, width: 200, height: 34), CGRect(x: 13, y: 27, width: 180, height: 44)]
    let states: [(String, (UITextField) -> Void)] = [
        ("placeholder", { $0.placeholder = "Hint" }),
        ("right", { $0.placeholder = "Hint"; $0.textAlignment = .right }),
        ("text", { $0.placeholder = "Hint"; $0.text = "typed words" }),
        ("secure", { $0.text = "typed words"; $0.isSecureTextEntry = true }),
    ]
    for (name, style) in styles {
        for (state, apply) in states {
            let field = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 34))
            field.borderStyle = style
            apply(field)
            r.record(name + "_" + state + "Text", bounds.map { numbers(field.textRect(forBounds: $0)) })
            r.record(name + "_" + state + "Placeholder", bounds.map { numbers(field.placeholderRect(forBounds: $0)) })
        }
    }
}
