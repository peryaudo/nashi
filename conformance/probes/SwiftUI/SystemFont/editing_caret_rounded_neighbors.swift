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
    let values = [Double(rect.origin.x), Double(rect.origin.y), Double(rect.size.width), Double(rect.size.height)]
    // A null or infinite rectangle has no JSON form.
    return values.allSatisfy { $0.isFinite && abs($0) < 1_000_000 } ? values : []
}

// The field, its font, its rectangles and each public descendant in depth-first order, all in
// the field's coordinates. `shown` is the product of the alphas from the field down to the
// view, 0 where one of them is hidden. Reads without laying out.
@MainActor
private func read(_ r: Recorder, _ key: String, _ field: UITextField) {
    r.record(key + ".bounds", coordinates(field.bounds), as: .geometry)
    r.record(key + ".displayScale", Double(field.traitCollection.displayScale), as: .geometry)
    if let font = field.font {
        r.record(key + ".font", [Double(font.pointSize), Double(font.ascender), Double(font.descender),
                                 Double(font.leading), Double(font.lineHeight)], as: .geometry)
    } else {
        r.record(key + ".font", "<nil>")
    }
    r.record(key + ".textRect", coordinates(field.textRect(forBounds: field.bounds)), as: .geometry)
    r.record(key + ".editingRect", coordinates(field.editingRect(forBounds: field.bounds)), as: .geometry)
    r.record(key + ".caretStart", coordinates(field.caretRect(for: field.beginningOfDocument)), as: .geometry)
    r.record(key + ".caretEnd", coordinates(field.caretRect(for: field.endOfDocument)), as: .geometry)
    var index = 0
    func walk(_ view: UIView, _ shown: Double) {
        for child in view.subviews {
            let visible = child.isHidden ? 0 : shown * Double(child.alpha)
            if let name = listedName(child) {
                let item = key + "." + String(index)
                index += 1
                r.record(item + ".class", name)
                r.record(item + ".inField", coordinates(child.convert(child.bounds, to: field)), as: .geometry)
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
    ProbeRunLoop.run(for: 0.04)
    window.layoutIfNeeded()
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

// One field from focus to resignation. "inserted" and "returned" are read with no layout since
// the call before them.
@MainActor
private func follow(_ r: Recorder, _ key: String, _ stage: Stage) {
    defer { stage.close() }
    settle(stage.window)
    guard let field = stage.field else { r.record(key + "found", false); return }
    r.record(key + "became", field.becomeFirstResponder())
    settle(stage.window)
    read(r, key + "empty", field)
    field.insertText("Nashi")
    read(r, key + "inserted", field)
    settle(stage.window)
    read(r, key + "beforeReturn", field)
    _ = field.delegate?.textFieldShouldReturn?(field)
    read(r, key + "returned", field)
    settle(stage.window)
    read(r, key + "settled", field)
    r.record(key + "resignation", field.resignFirstResponder())
    settle(stage.window)
    read(r, key + "resigned", field)
}

@MainActor
func probe_SwiftUI_SystemFont_editing_caret_rounded_neighbors(_ r: Recorder) {
    for size in [19, 21] {
        let store = Store()
        follow(r, "size\(size).", Stage(TextField("Name", text: store.binding)
            .textFieldStyle(.roundedBorder)
            .submitLabel(.done)
            .font(Font.system(size: CGFloat(size)))))
    }
}
