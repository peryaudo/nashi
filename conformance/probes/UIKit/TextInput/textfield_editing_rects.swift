// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_textfield_editing_rects(_ r: Recorder) {
    func numbers(_ rect: CGRect) -> [Double] {
        if rect.isNull { return [] }
        return [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].map { (Double($0) * 1_000_000).rounded() / 1_000_000 }
    }
    let styles: [(String, UITextField.BorderStyle)] = [("none", .none), ("line", .line), ("bezel", .bezel), ("roundedRect", .roundedRect)]
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 240, height: 240))
    let controller = UIViewController()
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        original?.makeKey()
    }
    let bounds = [CGRect(x: 0, y: 0, width: 200, height: 34), CGRect(x: 13, y: 27, width: 180, height: 44)]
    for (name, style) in styles {
        for (state, text) in [("empty", ""), ("filled", "typed words")] {
            let field = UITextField(frame: CGRect(x: 10, y: 30, width: 200, height: 34))
            field.borderStyle = style
            field.placeholder = "Hint"
            field.text = text
            controller.view.addSubview(field)
            r.record(name + "_" + state + "Focused", field.becomeFirstResponder())
            r.record(name + "_" + state + "Text", bounds.map { numbers(field.textRect(forBounds: $0)) })
            r.record(name + "_" + state + "Placeholder", bounds.map { numbers(field.placeholderRect(forBounds: $0)) })
            _ = field.resignFirstResponder()
            field.removeFromSuperview()
        }
    }
}
