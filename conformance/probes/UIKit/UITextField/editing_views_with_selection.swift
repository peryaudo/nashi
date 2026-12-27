// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

// The public class of a view, told by identity; a view of any other class is not listed.
@MainActor
private func listedName(_ view: UIView) -> String? {
    let known: [(AnyClass, String)] = [
        (UIView.self, "UIView"), (UILabel.self, "UILabel"), (UIImageView.self, "UIImageView"),
        (UIControl.self, "UIControl"), (UIScrollView.self, "UIScrollView")]
    let own = ObjectIdentifier(type(of: view))
    return known.first { ObjectIdentifier($0.0) == own }?.1
}

private func coordinates(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

// Each public descendant in depth-first order. `shown` is the product of the alphas from the
// field down to the view, 0 where one of them is hidden.
@MainActor
private func read(_ r: Recorder, _ key: String, _ field: UITextField) {
    var index = 0
    func walk(_ view: UIView, _ shown: Double) {
        for child in view.subviews {
            let visible = child.isHidden ? 0 : shown * Double(child.alpha)
            if let name = listedName(child) {
                let item = key + "." + String(index)
                index += 1
                r.record(item + ".class", name)
                r.record(item + ".local", coordinates(child.frame), as: .geometry)
                r.record(item + ".inField", coordinates(child.convert(child.bounds, to: field)), as: .geometry)
                var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
                if let color = child.backgroundColor?.resolvedColor(with: child.traitCollection),
                   color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
                    r.record(item + ".color", [Double(red), Double(green), Double(blue), Double(alpha)], as: .color)
                } else {
                    r.record(item + ".color", "<none>")
                }
                r.record(item + ".radius", Double(child.layer.cornerRadius), as: .geometry)
                r.record(item + ".hidden", child.isHidden)
                r.record(item + ".shown", visible)
            }
            walk(child, visible)
        }
    }
    walk(field, 1)
    r.record(key + ".count", index)
    r.record(key + ".first", field.isFirstResponder)
    r.record(key + ".text", field.text ?? "<nil>")
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.08)
    window.layoutIfNeeded()
}

@MainActor
private func select(_ r: Recorder, _ key: String, _ field: UITextField, _ start: Int, _ end: Int) {
    guard let first = field.position(from: field.beginningOfDocument, offset: start),
          let last = field.position(from: field.beginningOfDocument, offset: end) else {
        r.record(key + ".positions", false)
        return
    }
    field.selectedTextRange = field.textRange(from: first, to: last)
    r.record(key + ".emptyRange", field.selectedTextRange?.isEmpty ?? true)
    if let range = field.selectedTextRange {
        let start: UITextPosition = range.start
        let end: UITextPosition = range.end
        r.record(key + ".emptyBetweenEnds", field.textRange(from: start, to: end)?.isEmpty ?? true)
    }
}

private final class Resigner: NSObject, UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

@MainActor
private final class Stage {
    let window = UIWindow(frame: UIScreen.main.bounds)
    let field = UITextField(frame: CGRect(x: 20, y: 100, width: 240, height: 40))
    private let original: UIWindow?
    private let animations = UIView.areAnimationsEnabled
    private let resigner = Resigner()

    init(size: CGFloat) {
        let keys = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
        original = keys.count == 1 ? keys.first : nil
        UIView.setAnimationsEnabled(false)
        field.font = UIFont(name: "BIZUDGothic-Regular", size: size)
        field.returnKeyType = .done
        field.delegate = resigner
        let controller = UIViewController()
        window.rootViewController = controller
        controller.view.addSubview(field)
        window.makeKeyAndVisible()
    }

    func close() {
        _ = field.resignFirstResponder()
        ProbeRunLoop.run(for: 0.02)
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
}

@MainActor
func probe_UIKit_UITextField_editing_views_with_selection(_ r: Recorder) {
    let stage = Stage(size: 17)
    defer { stage.close() }
    let field = stage.field
    settle(stage.window)
    _ = field.becomeFirstResponder()
    settle(stage.window)
    field.insertText("Hello world")
    settle(stage.window)
    read(r, "caret", field)
    select(r, "some", field, 2, 7)
    settle(stage.window)
    read(r, "some", field)
    select(r, "all", field, 0, 11)
    settle(stage.window)
    read(r, "all", field)
    select(r, "collapsed", field, 2, 2)
    settle(stage.window)
    read(r, "collapsed", field)
}
