// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_walnut_harbor_survey(_ r: Recorder) {
    func numbers(_ rect: CGRect) -> [Double] {
        if rect.isNull { return [] }
        return [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].map { (Double($0) * 1_000_000).rounded() / 1_000_000 }
    }
    let styles: [(String, UITextField.BorderStyle)] = [("none", .none), ("line", .line), ("bezel", .bezel), ("roundedRect", .roundedRect)]
    let bounds = [CGRect(x: 0, y: 0, width: 150, height: 44), CGRect(x: 0, y: 0, width: 64, height: 18),
                  CGRect(x: -9, y: 5, width: 420, height: 90)]
    for (name, style) in styles {
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: 150, height: 44))
        field.borderStyle = style
        field.textAlignment = .center
        field.placeholder = "Name"
        r.record(name + "Text", bounds.map { numbers(field.textRect(forBounds: $0)) })
        r.record(name + "Placeholder", bounds.map { numbers(field.placeholderRect(forBounds: $0)) })
    }
}
