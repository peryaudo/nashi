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
}

private final class Store: @unchecked Sendable {
    var text = ""
    var binding: Binding<String> {
        Binding(get: { self.text }, set: { self.text = $0 })
    }
}

@MainActor
private final class Stage {
    let window = UIWindow(frame: UIScreen.main.bounds)
    private let original: UIWindow?
    private let animations = UIView.areAnimationsEnabled

    init(_ content: some View) {
        let keys = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
        original = keys.count == 1 ? keys.first : nil
        UIView.setAnimationsEnabled(false)
        window.rootViewController = UIHostingController(rootView: content
            .font(Font.custom("BIZUDGothic-Regular", fixedSize: 17))
            .environment(\.locale, Locale(identifier: "en_US")))
        window.makeKeyAndVisible()
    }

    var field: UITextField? {
        var pending: [UIView] = [window]
        while let view = pending.popLast() {
            if let field = view as? UITextField { return field }
            pending.append(contentsOf: view.subviews.reversed())
        }
        return nil
    }

    func close() {
        _ = field?.resignFirstResponder()
        ProbeRunLoop.run(for: 0.02)
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
}

@MainActor
func probe_SwiftUI_TextFields_editing_views_of_secure_field_with_selection(_ r: Recorder) {
    let store = Store()
    let stage = Stage(SecureField("Secret", text: store.binding))
    defer { stage.close() }
    settle(stage.window)
    guard let field = stage.field else { r.record("found", false); return }
    _ = field.becomeFirstResponder()
    settle(stage.window)
    field.insertText("abcdef")
    settle(stage.window)
    read(r, "caret", field)
    select(r, "some", field, 1, 4)
    settle(stage.window)
    read(r, "some", field)
    select(r, "all", field, 0, 6)
    settle(stage.window)
    read(r, "all", field)
    select(r, "collapsed", field, 1, 1)
    settle(stage.window)
    read(r, "collapsed", field)
}
