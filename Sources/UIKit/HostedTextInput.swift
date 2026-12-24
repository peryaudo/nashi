// SPDX-License-Identifier: Apache-2.0

// The UIKit side of SwiftUI's text fields (docs/spec/SwiftUI/TextFields.md, "Target behavior"): what a
// hosted input reports to its owner, the keyboard's notifications for it, and the vertical field's view.
import Foundation
import CoreGraphics
import QuartzCore
internal import NashiRuntime

// The delegate of a hosted field: the recorded one lets the return key through and runs no action
// for that call (SwiftUI/TextFields/submit_delegate_return).
@MainActor internal final class HostedTextHosting: NSObject, UITextFieldDelegate {
    var edited: () -> Void = {}
    var focusChanged: (Bool) -> Void = { _ in }
    var submit: () -> Void = {}
    // Set while its owner builds the picture again: taking the view out does not take its focus.
    var holdsFocus = false
    var wasUsed = false
    var isFocused = false
    var placeholderFont: UIFont?
    var placeholderColor: UIColor?

    func textFieldShouldReturn(_ textField: UITextField) -> Bool { true }

    func gainedFocus() {
        isFocused = true
        wasUsed = true
        postKeyboard([UIResponder.keyboardWillShowNotification, UIResponder.keyboardDidShowNotification], shown: true)
        focusChanged(true)
    }

    func lostFocus() {
        guard isFocused else { return }
        isFocused = false
        focusChanged(false)
        // Focus that moves on to another input leaves the keyboard up.
        RunLoop.main.perform { [weak self] in
            MainActor.assumeIsolated {
                guard !nashiKeyboardIsUp() else { return }
                self?.postKeyboard([UIResponder.keyboardWillHideNotification, UIResponder.keyboardDidHideNotification],
                                   shown: false)
            }
        }
    }

    func textWasEdited() {
        wasUsed = true
        edited()
    }

    private func postKeyboard(_ names: [NSNotification.Name], shown: Bool) {
        var frame = nashiKeyboardFrame()
        if !shown { frame.origin.y = UIScreen.main.bounds.maxY }
        let value = NSValue(bytes: &frame, objCType: "{CGRect={CGPoint=dd}{CGSize=dd}}")
        for name in names {
            NotificationCenter.default.post(name: name, object: nil,
                                            userInfo: [UIResponder.keyboardFrameEndUserInfoKey: value])
        }
    }
}

@MainActor internal protocol HostedTextInput: UIView {
    var hosting: HostedTextHosting? { get }
}

extension UITextField: HostedTextInput {}

// The view behind a field with a vertical axis: it takes text, and draws it on as many lines as it has.
@MainActor private final class HostedTextView: UITextView, HostedTextInput {
    var hosting: HostedTextHosting?
    private var stored = ""
    var placeholder = ""
    var textFont = UIFont.systemFont(ofSize: 17)
    var color = UIColor.label
    var alignment = NSTextAlignment.natural
    var isEnabled = true
    private var contentLayer: CALayer?
    // The public views of the recorded field: its text area, its scroll indicator and its text
    // (SwiftUI/TextFields/axis_vertical_placeholder_tree).
    private let area = UIView(frame: .zero)
    private let indicator = UIView(frame: .zero)
    private let label = UILabel(frame: .zero)

    init() {
        super.init(hostedFrame: .zero)
        indicator.backgroundColor = UIColor(white: 0, alpha: 0.35)
        indicator.layer.cornerRadius = 1.5
        label.backgroundColor = .clear
        label.isAccessibilityElement = false
        addSubview(HostedTextPart(containing: area))
        let holder = HostedTextPart(containing: indicator)
        holder.alpha = 0
        addSubview(holder)
        addSubview(label)
    }
    required init?(coder: NSCoder) { nashiUnimplemented("UITextView.init(coder:)") }

    override var text: String! {
        get { stored }
        set { stored = newValue ?? ""; setNeedsLayout() }
    }
    override var hasText: Bool { !stored.isEmpty }
    override func insertText(_ text: String) {
        stored += text
        setNeedsLayout()
        hosting?.textWasEdited()
    }
    override func deleteBackward() {
        guard !stored.isEmpty else { return }
        stored.removeLast()
        setNeedsLayout()
        hosting?.textWasEdited()
    }
    internal override var focusEligibility: Bool { isEnabled }
    internal override var privateSublayer: CALayer? { contentLayer }
    internal override func didAcquireFocus() { hosting?.gainedFocus() }
    internal override func focusDidChange() {
        if window?.focusedResponder !== self { hosting?.lostFocus() }
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = touches.first, bounds.contains(touch.location(in: self)) { _ = becomeFirstResponder() }
    }

    internal override func layoutBackingContents() {
        super.layoutBackingContents()
        area.superview?.frame = bounds
        area.frame = bounds
        indicator.superview?.frame = CGRect(x: 3, y: bounds.height - 6, width: max(0, bounds.width - 6), height: 3)
        indicator.frame = indicator.superview?.bounds ?? .zero
        label.text = stored.isEmpty ? placeholder : stored
        label.font = textFont
        label.frame = CGRect(x: 0, y: 0, width: bounds.width,
                             height: min(bounds.height, (textFont.lineHeight * 3).rounded(.up) / 3))
        contentLayer?.removeFromSuperlayer()
        contentLayer = nil
        let shown = stored.isEmpty ? placeholder : stored
        let scale = window?.screen.scale ?? UIScreen.main.scale
        let size = bounds.size
        guard !shown.isEmpty, size.width > 0, size.height > 0, size.width * scale <= 16_384,
              size.height * scale <= 16_384, textFont.pointSize.isFinite, textFont.pointSize > 0 else { return }
        guard let context = CGContext(data: nil, width: Int((size.width * scale).rounded(.up)),
                                      height: Int((size.height * scale).rounded(.up)), bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { nashiUnimplemented("UITextView drawing") }
        context.scaleBy(x: scale, y: scale)
        let paint = stored.isEmpty ? hosting?.placeholderColor ?? .placeholderText : color
        context.setFillColor(paint.resolvedColor(with: styleTraits).cgColor)
        func width(_ line: String) -> CGFloat {
            (textFont.runs(line) ?? [(textFont.face, line)]).reduce(0) {
                $0 + $1.face.drawnAdvance($1.text) * textFont.pointSize / CGFloat($1.face.units)
            }
        }
        // Lines break between words, and inside a word that is wider than the view.
        var lines: [String] = []
        for paragraph in shown.split(separator: "\n", omittingEmptySubsequences: false) {
            var line = ""
            for word in paragraph.split(separator: " ", omittingEmptySubsequences: false) {
                let longer = line.isEmpty ? String(word) : line + " " + word
                if line.isEmpty || width(longer) <= size.width {
                    line = longer
                } else {
                    lines.append(line)
                    line = String(word)
                }
                while line.count > 1 && width(line) > size.width {
                    var head = line
                    while head.count > 1 && width(head) > size.width { head.removeLast() }
                    lines.append(head)
                    line.removeFirst(head.count)
                }
            }
            lines.append(line)
        }
        for (index, line) in lines.enumerated() {
            let top = CGFloat(index) * textFont.lineHeight
            guard top < size.height else { break }
            let spare = max(0, size.width - width(line))
            context.saveGState()
            context.translateBy(x: alignment == .center ? spare / 2 : alignment == .right ? spare : 0,
                                y: size.height - top - textFont.ascender)
            if !line.isEmpty { nashiFillText(line, font: textFont, in: context, member: "UITextView drawing") }
            context.restoreGState()
        }
        guard let image = context.makeImage() else { nashiUnimplemented("UITextView drawing") }
        let target = CALayer()
        target.frame = bounds
        target.contentsScale = scale
        target.contents = image
        layer.insertSublayer(target, at: 0)
        contentLayer = target
    }
}

// A view of no public class around a part.
@MainActor private final class HostedTextPart: UIView {
    init(containing view: UIView) {
        super.init(frame: .zero)
        addSubview(view)
    }
    required init?(coder: NSCoder) { nashiUnimplemented("UIView.init(coder:)") }
}

// Session text: in a hosted single line field a newline is the keyboard's return key, which ends the
// editing. False where text is left over and no input has the focus to take it.
@MainActor internal func deliverSessionText(_ text: String, to input: any UIKeyInput) -> Bool {
    guard let field = input as? UITextField, field.hosting != nil, text.contains(where: \.isNewline) else {
        input.insertText(text)
        return true
    }
    var target: (any UIKeyInput)? = field
    for (index, part) in text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).enumerated() {
        if index > 0 {
            guard let current = target else { return false }
            if let hosting = (current as? any HostedTextInput)?.hosting, current is UITextField {
                hosting.submit()
            } else {
                current.insertText("\n")
            }
            target = focusedInput()
        }
        if !part.isEmpty {
            guard let current = target else { return false }
            current.insertText(String(part))
        }
    }
    return true
}

// Nashi-owned Swift ABI entry points for SwiftUI's text fields.
@_silgen_name("_NashiIsSystemFont")
@usableFromInline
@MainActor
internal func nashiIsSystemFont(_ font: UIFont) -> Bool { font.isSystem }

@_silgen_name("_NashiHostTextInput")
@usableFromInline
@MainActor
internal func nashiHostTextInput(_ view: UIView, _ edited: @escaping () -> Void,
                                 _ focusChanged: @escaping (Bool) -> Void, _ submit: @escaping () -> Void) {
    let hosting: HostedTextHosting
    if let field = view as? UITextField {
        hosting = field.hosting ?? HostedTextHosting()
        field.hosting = hosting
        field.delegate = hosting
    } else if let area = view as? HostedTextView {
        hosting = area.hosting ?? HostedTextHosting()
        area.hosting = hosting
    } else {
        nashiUnimplemented("a hosted text input of \(type(of: view))")
    }
    hosting.edited = edited
    hosting.focusChanged = focusChanged
    hosting.submit = submit
}

@_silgen_name("_NashiHoldHostedFocus")
@usableFromInline
@MainActor
internal func nashiHoldHostedFocus(_ view: UIView, _ hold: Bool) {
    (view as? any HostedTextInput)?.hosting?.holdsFocus = hold
}

@_silgen_name("_NashiHostedTextWasUsed")
@usableFromInline
@MainActor
internal func nashiHostedTextWasUsed(_ view: UIView) -> Bool {
    (view as? any HostedTextInput)?.hosting?.wasUsed ?? false
}

@_silgen_name("_NashiSetHostedPlaceholderLook")
@usableFromInline
@MainActor
internal func nashiSetHostedPlaceholderLook(_ view: UIView, _ font: UIFont?, _ color: UIColor?) {
    let hosting = (view as? any HostedTextInput)?.hosting
    hosting?.placeholderFont = font
    hosting?.placeholderColor = color
    view.setNeedsLayout()
}

@_silgen_name("_NashiMakeHostedTextView")
@usableFromInline
@MainActor
internal func nashiMakeHostedTextView() -> UITextView { HostedTextView() }

@_silgen_name("_NashiSetHostedTextViewLook")
@usableFromInline
@MainActor
internal func nashiSetHostedTextViewLook(_ view: UITextView, _ placeholder: String, _ font: UIFont,
                                         _ color: UIColor, _ alignment: NSTextAlignment, _ enabled: Bool) {
    guard let area = view as? HostedTextView else { nashiUnimplemented("UITextView hosting") }
    area.placeholder = placeholder
    area.textFont = font
    area.color = color
    area.alignment = alignment
    area.isEnabled = enabled
    if !enabled && area.isFirstResponder { _ = area.resignFirstResponder() }
    area.setNeedsLayout()
}
