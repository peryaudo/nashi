// SPDX-License-Identifier: Apache-2.0

// The views of an open alert or confirmation dialog. The plain `UIView`s and `UILabel`s are the ones
// iOS has in its window; the rest is drawn by classes of this file (docs/spec/SwiftUI/Dialogs.md,
// "Target behavior").
import Foundation
import UIKit
import CoreGraphics
internal import NashiFontBackend
internal import NashiRuntime

@_silgen_name("_NashiHostTextInput")
@MainActor
private func nashiHostTextInput(_ view: UIView, _ edited: @escaping () -> Void,
                                _ focusChanged: @escaping (Bool) -> Void, _ submit: @escaping () -> Void)

@MainActor internal final class DialogController: UIViewController {
    var closing = false
    // It stays open while its binding reads false.
    var keptOpen = false
    // What an alert that was asked for meanwhile does once this dialog has closed.
    var afterClosing: ((_ afterWrite: Bool) -> Void)?
    var choose: (DialogController, DialogAction) -> Void = { _, _ in }
    var dismissOutside: (DialogController) -> Void = { _ in }
    private let content: DialogContent
    let kind: DialogKind
    private var limit = CGFloat.greatestFiniteMagnitude
    private let anchor: CGRect
    private let environment: EnvironmentValues
    private var buttons: [DialogButtonView] = []
    private var fields: [UITextField] = []
    // What each field last took from or gave to its binding, and what shows a new value.
    private var values: [String] = []
    private var shows: [(String) -> Void] = []

    init(content: DialogContent, kind: DialogKind, anchor: CGRect, environment: EnvironmentValues) {
        self.content = content
        self.kind = kind
        self.anchor = anchor
        self.environment = environment
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
    }
    required init?(coder: NSCoder) { nashiUnimplemented("DialogController.init(coder:)") }

    func present(on root: UIViewController) {
        root.present(self, animated: false) { [weak self] in self?.assemble() }
    }

    // A field shows what code writes to its binding while the alert is open.
    func show(_ texts: [String]) {
        guard texts.count == values.count else { return }
        for (index, text) in texts.enumerated() where text != values[index] {
            values[index] = text
            shows[index](text)
        }
    }

    // A button follows the `disabled` of the latest evaluation; its title and action stay.
    func enable(_ actions: [DialogAction]) {
        for button in buttons {
            guard let action = actions.first(where: { $0.title == button.action.title }) else { continue }
            button.setEnabled(action.enabled)
        }
    }

    private func assemble() {
        guard !closing, let wrapper = view.superview, let window = view.window else { return }
        modalPresentationStyle = kind == .alert ? .custom : .popover
        let screen = window.bounds
        var top = window.safeAreaInsets.top
        let asksKeyboard = kind == .alert && !content.fields.isEmpty
        let bottom = asksKeyboard ? nashiKeyboardFrame().minY : screen.height - window.safeAreaInsets.bottom
        // A taller one stops 10 points from each end and scrolls.
        limit = max(0, bottom - top - 20)
        if kind == .alert {
            let width = min(320, screen.width - 32)
            let height = fill(width: width)
            top += ((bottom - top) - height) / 2
            let dim = UIView(frame: screen)
            dim.backgroundColor = UIColor(white: 0, alpha: 0.2)
            let clear = UIView(frame: screen)
            let frame = CGRect(x: ((screen.width - width) / 2).rounded(), y: (top * 3).rounded() / 3, width: width, height: height)
            let plate = DialogLayer(frame: frame)
            plate.addSubview(DialogShadow(plate: plate.bounds, radius: 34, reach: 32, strength: 0.055, drop: 8))
            view.frame = plate.bounds
            plate.addSubview(view)
            let surface = DialogLayer(frame: view.bounds)
            surface.backgroundColor = .dialogPlate(light: 0.937)
            surface.layer.cornerRadius = 34
            view.insertSubview(surface, at: 0)
            wrapper.addSubview(dim)
            wrapper.addSubview(clear)
            wrapper.addSubview(plate)
        } else {
            let width = dialogWidth(screen: screen)
            let height = fill(width: width)
            let place = DialogPlace(anchor: anchor, size: CGSize(width: width, height: height), window: window)
            let outside = DialogBackdrop(frame: screen)
            outside.tapped = { [weak self] in
                guard let self else { return }
                dismissOutside(self)
            }
            let holder = DialogLayer(frame: place.outer)
            holder.tintColor = UIColor(red: 0, green: 122.0 / 255, blue: 1, alpha: 1)
            let body = place.content.offsetBy(dx: -place.outer.minX, dy: -place.outer.minY)
            holder.addSubview(DialogShadow(plate: body, radius: 34, reach: 140, strength: 0.083, drop: 0))
            if let tip = place.tip {
                let point = DialogLayer(frame: CGRect(x: tip.x - place.outer.minX - 9, y: tip.y - place.outer.minY - 9,
                                                      width: 18, height: 18))
                point.backgroundColor = .dialogPlate(light: 0.961)
                point.transform = CGAffineTransform(rotationAngle: .pi / 4)
                holder.addSubview(point)
            }
            let surface = DialogLayer(frame: body)
            surface.backgroundColor = .dialogPlate(light: 0.961)
            surface.layer.cornerRadius = 34
            holder.addSubview(surface)
            holder.addSubview(UIView(frame: holder.bounds))
            view.frame = body
            holder.addSubview(view)
            wrapper.addSubview(outside)
            wrapper.addSubview(holder)
        }
        describe(view)
        _ = fields.first?.becomeFirstResponder()
    }

    // The labels are elements with no accessibility client too, as UIKit's are.
    private func describe(_ part: UIView) {
        if let label = part as? UILabel, !(label.superview is UITextField) {
            label.isAccessibilityElement = true
            label.accessibilityLabel = label.text
            label.accessibilityTraits = .staticText
            label.accessibilityFrame = label.convert(label.bounds, to: view.window)
        }
        for child in part.subviews { describe(child) }
    }

    private func dialogWidth(screen: CGRect) -> CGFloat {
        let widest = content.actions.map { measure($0.title, size: 17, weight: .regular, width: .greatestFiniteMagnitude).width }.max() ?? 0
        return min(max(240, widest + 64), screen.width - 36)
    }

    // Puts the content into the controller's view and returns the height it takes.
    private func fill(width: CGFloat) -> CGFloat {
        if kind == .alert {
            let inner = UIView(frame: .zero)
            view.addSubview(inner)
            let height = fillContent(inner, width: width)
            inner.frame = CGRect(x: 0, y: 0, width: width, height: height)
            inner.layer.cornerRadius = 34
            return height
        }
        let outer = UIView(frame: .zero)
        let clear = UIView(frame: .zero)
        let inner = UIView(frame: .zero)
        view.addSubview(outer)
        outer.addSubview(clear)
        outer.addSubview(inner)
        let height = fillContent(inner, width: width)
        for part in [outer, clear, inner] { part.frame = CGRect(x: 0, y: 0, width: width, height: height) }
        return height
    }

    private func fillContent(_ into: UIView, width: CGFloat) -> CGFloat {
        let header = fillHeader(into, width: width)
        indicator(into, CGRect(x: width - 6, y: -39, width: 3, height: 36))
        indicator(into, CGRect(x: -39, y: header - 6, width: 36, height: 3))
        let fieldsHeight = fillFields(into, width: width, top: header)
        let top = header + fieldsHeight
        let height = fillButtons(into, width: width, top: top)
        let total = top + height
        let shown = min(total, limit)
        indicator(into, CGRect(x: width - 6, y: top + 90, width: 3, height: 7))
        indicator(into, CGRect(x: 90, y: shown - 6, width: 7, height: 3))
        if total > limit {
            let scroll = DialogScroll(frame: CGRect(x: 0, y: 0, width: width, height: shown))
            for part in into.subviews { scroll.addSubview(part) }
            scroll.contentSize = CGSize(width: width, height: total)
            scroll.showRows()
            into.addSubview(scroll)
        }
        return shown
    }

    private func fillHeader(_ into: UIView, width: CGFloat) -> CGFloat {
        into.addSubview(UIView(frame: CGRect(x: 0, y: 0, width: width, height: 0)))
        var texts: [(label: UILabel, height: CGFloat)] = []
        let textWidth = width - 60
        if let title = content.title {
            texts.append(label(title, size: 17, weight: .semibold, pitch: 22, color: .label, width: textWidth))
        }
        if let message = content.message {
            // Without a title the message takes its place and size.
            texts.append(texts.isEmpty
                ? label(message, size: 17, weight: .regular, pitch: 22, color: .label, width: textWidth)
                : label(message, size: 15, weight: .regular, pitch: 20, color: .secondaryLabel, width: textWidth))
        }
        let gap: CGFloat = kind == .alert && content.fields.isEmpty ? 22.0 / 3 : 23.0 / 3
        var bottom: CGFloat = 22
        for (index, text) in texts.enumerated() {
            text.label.frame = CGRect(x: 30, y: bottom + (index == 0 ? 0 : gap), width: textWidth, height: text.height)
            bottom = text.label.frame.maxY
        }
        var height: CGFloat = 0
        if !texts.isEmpty {
            height = bottom + (texts.count > 1 ? 13.0 / 3 : kind == .alert ? 4 : 2)
            if kind == .alert && content.fields.isEmpty {
                // An alert's header has whole points, and gives up the rest above the text.
                let whole = height.rounded()
                for text in texts { text.label.frame.origin.y -= max(0, height - whole) }
                height = whole
            }
        }
        for text in texts { into.addSubview(text.label) }
        if kind == .alert { into.addSubview(UIView(frame: CGRect(x: width / 2, y: 0, width: 0, height: 0))) }
        into.addSubview(UIView(frame: CGRect(x: 0, y: 0, width: width, height: 0)))
        if kind == .confirmation { into.addSubview(UIView(frame: CGRect(x: 0, y: 0, width: width, height: 0))) }
        return height
    }

    private func fillFields(_ into: UIView, width: CGFloat, top: CGFloat) -> CGFloat {
        guard !content.fields.isEmpty else { return 0 }
        for (index, field) in content.fields.enumerated() {
            let frame = CGRect(x: 30, y: top + 19 + CGFloat(index) * 48, width: width - 60, height: 35)
            let back = DialogLayer(frame: frame.insetBy(dx: -10, dy: 0))
            back.backgroundColor = .tertiarySystemFill
            back.layer.cornerRadius = 12
            into.addSubview(back)
            into.addSubview(input(field, frame: frame))
        }
        return 19 + CGFloat(content.fields.count) * 48 - 13 + 10
    }

    private func input(_ field: DialogField, frame: CGRect) -> UITextField {
        let input = UITextField(frame: frame)
        input.font = .systemFont(ofSize: 17)
        input.placeholder = field.placeholder
        input.isSecureTextEntry = field.secure
        let value = field.text.wrappedValue
        input.text = value
        let placeholder = UILabel(frame: CGRect(x: 0, y: 22.0 / 3, width: frame.width, height: 61.0 / 3))
        placeholder.text = field.placeholder
        placeholder.isAccessibilityElement = false
        input.addSubview(placeholder)
        // The field states its text, or its prompt while empty, as a `TextField` of a page does.
        let state = { [weak input, weak placeholder] in
            guard let input else { return }
            let typed = input.text ?? ""
            placeholder?.isHidden = !typed.isEmpty
            let shown = field.secure ? String(repeating: "\u{2022}", count: typed.count) : typed
            input.accessibilityValue = !shown.isEmpty ? shown : field.placeholder.isEmpty ? nil : field.placeholder
        }
        state()
        let index = values.count
        values.append(value)
        shows.append { [weak input] text in
            input?.text = text
            state()
        }
        let write = { [weak self, weak input] in
            guard let input else { return }
            state()
            field.text.wrappedValue = input.text ?? ""
            self?.values[index] = field.text.wrappedValue
        }
        let environment = field.marks.environment
        input.keyboardType = environment.textFieldKeyboard
        input.returnKeyType = environment.textFieldReturnKey
        input.autocapitalizationType = environment.textFieldCapitalization
        input.isEnabled = field.marks.enabled
        // iOS runs no `onSubmit` for the return key of a field in an alert.
        nashiHostTextInput(input, write, { _ in write() }, {})
        fields.append(input)
        return input
    }

    // Two buttons of an alert stand side by side when both titles fit; otherwise they are stacked,
    // the cancel button last.
    private func fillButtons(_ into: UIView, width: CGFloat, top: CGFloat) -> CGFloat {
        let actions = content.actions
        let count = actions.count
        guard count > 0 else { return 0 }
        let full = width - 32
        let half = (full - 8) / 2
        let paired = kind == .alert && count == 2
            && actions.allSatisfy { measure($0.title, size: 17, weight: .regular, width: .greatestFiniteMagnitude).width <= half - 24 }
        let cancel = actions.firstIndex { $0.role == .cancel }
        for (index, action) in actions.enumerated() {
            let frame: CGRect
            if paired {
                let column = cancel.map { index == $0 ? 0 : 1 } ?? index
                frame = CGRect(x: 16 + CGFloat(column) * (half + 8), y: top + 16, width: half, height: 48)
            } else {
                var row = index
                if let cancel { row = index == cancel ? count - 1 : index > cancel ? index - 1 : index }
                frame = CGRect(x: 16, y: top + 16 + CGFloat(row) * 56, width: full, height: 48)
            }
            into.addSubview(button(action, frame: frame))
        }
        let rows = paired ? 1 : count
        return 32 + CGFloat(rows) * 56 - 8
    }

    private func button(_ action: DialogAction, frame: CGRect) -> DialogButtonView {
        let button = DialogButtonView(action: action, frame: frame)
        // The plate under a button is darker than the recorded fill alone makes it.
        let under = DialogLayer(frame: button.bounds)
        under.backgroundColor = .dialogPlate(light: kind == .alert ? 0.872 : 0.899)
        under.layer.cornerRadius = 24
        button.addSubview(under)
        let back = UIView(frame: button.bounds)
        back.backgroundColor = .tertiarySystemFill
        back.layer.cornerRadius = 24
        let natural = measure(action.title, size: 17, weight: .regular, width: .greatestFiniteMagnitude).width
        let width = min(natural, frame.width - 24)
        let holder = UIView(frame: CGRect(x: pixel((frame.width - width) / 2), y: 0, width: width, height: 48))
        let title = label(action.title, size: 17, weight: .regular, pitch: 22, color: .label, width: width, lines: 1).label
        title.frame = CGRect(x: 0, y: 14, width: width, height: 61.0 / 3)
        title.tintColor = action.role == .destructive ? .systemRed : .label
        holder.addSubview(title)
        button.addSubview(back)
        button.addSubview(holder)
        button.show(title) { [environment] enabled in
            let color: UIColor = !enabled ? .tertiaryLabel : action.role == .destructive ? .systemRed : .label
            draw(title, color: color, pitch: 22, environment: environment)
        }
        button.tapped = { [weak self] in
            guard let self else { return }
            choose(self, action)
        }
        buttons.append(button)
        return button
    }

    // The bars of the two scroll views iOS keeps in the plate, which are not seen.
    private func indicator(_ into: UIView, _ frame: CGRect) {
        let holder = DialogLayer(frame: frame)
        holder.alpha = 0
        let bar = UIView(frame: holder.bounds)
        bar.backgroundColor = UIColor(white: 0, alpha: 0.35)
        bar.layer.cornerRadius = 1.5
        holder.addSubview(bar)
        into.addSubview(holder)
    }

    private func measure(_ text: String, size: CGFloat, weight: Font.Weight, width: CGFloat, pitch: CGFloat = 0) -> CGSize {
        let style = dialogFont(size: size, weight: weight, environment: environment)
        let size = Text.measure(text, font: style.font, face: style.face,
                                      proposal: CGSize(width: width, height: .greatestFiniteMagnitude),
                                      alignment: .leading, direction: environment.layoutDirection,
                                      modifiers: modifiers(style.font, pitch: pitch))
        return CGSize(width: pixel(size.width), height: pixel(size.height))
    }

    private func label(_ text: String, size: CGFloat, weight: Font.Weight, pitch: CGFloat, color: UIColor,
                       width: CGFloat, lines: Int? = nil) -> (label: UILabel, height: CGFloat) {
        let height = lines == nil ? measure(text, size: size, weight: weight, width: width, pitch: pitch).height : 61.0 / 3
        let label = UILabel(frame: CGRect(x: 0, y: 0, width: width, height: height))
        label.text = text
        label.font = dialogFont(size: size, weight: weight, environment: environment).font
        label.textColor = color == .secondaryLabel ? .secondaryLabel : .label
        if lines == nil { draw(label, color: color, pitch: pitch, environment: environment) }
        return (label, height)
    }
}

private func pixel(_ value: CGFloat) -> CGFloat { (value * 3 - 0.001).rounded(.up) / 3 }

@MainActor private func dialogFont(size: CGFloat, weight: Font.Weight,
                                   environment: EnvironmentValues) -> (font: UIFont, face: FontFace) {
    Text(verbatim: "").font(.system(size: size, weight: weight)).resolvedFont(in: environment)
}

@MainActor private func modifiers(_ font: UIFont, pitch: CGFloat) -> TextLayoutModifiers {
    var result = TextLayoutModifiers()
    if let stack = TextLineStack(font: font), pitch > stack.step { result.spacing = pitch - stack.lineHeight }
    return result
}

// The label keeps the text for callers; its picture holds as many lines as its frame.
@MainActor private func draw(_ label: UILabel, color: UIColor, pitch: CGFloat, environment: EnvironmentValues) {
    let weight: Font.Weight = label.font.fontDescriptor.symbolicTraits.contains(.traitBold) ? .semibold : .regular
    let style = dialogFont(size: label.font.pointSize, weight: weight, environment: environment)
    let rect = CGRect(origin: .zero, size: label.bounds.size)
    let traits = UITraitCollection(userInterfaceStyle: environment.colorScheme == .dark ? .dark : .light)
    let image = Text.image(label.text ?? "", font: style.font, face: style.face, rect: rect, visible: rect,
                                 color: color.resolvedColor(with: traits), environment: environment,
                                 modifiers: modifiers(style.font, pitch: pitch))
    label.layer.contentsScale = UIScreen.main.scale
    label.layer.contents = image?.cgImage
}

// Where a confirmation dialog stands: above the view it belongs to if it fits there, else below,
// else beside it, the plate's arrow pointing at the view.
private struct DialogPlace {
    var outer: CGRect
    var content: CGRect
    var tip: CGPoint?

    @MainActor init(anchor: CGRect, size: CGSize, window: UIWindow) {
        let arrow: CGFloat = 13
        let safe = window.bounds.inset(by: window.safeAreaInsets)
        // The view's origin is taken on the pixel grid and the plate's on whole points.
        let x = ((anchor.minX * 3).rounded(.down) / 3 + anchor.width / 2 - size.width / 2 + 0.001).rounded(.down)
        let across = x >= 8 && x + size.width <= window.bounds.width - 8
        let y = (anchor.midY - size.height / 2).rounded()
        // A dialog keeps 10 points from the top and the bottom of the safe area.
        if across && anchor.minY - arrow - size.height >= safe.minY + 10 {
            let lowest = safe.maxY - 10 - arrow - size.height
            outer = CGRect(x: x, y: (min(anchor.minY - arrow - size.height, lowest) + 0.001).rounded(), width: size.width,
                           height: size.height + arrow)
            content = CGRect(origin: outer.origin, size: size)
            tip = CGPoint(x: anchor.midX, y: content.maxY)
        } else if across && anchor.maxY + arrow + size.height <= safe.maxY - 10 {
            outer = CGRect(x: x, y: anchor.maxY.rounded(), width: size.width, height: size.height + arrow)
            content = CGRect(x: x, y: outer.minY + arrow, width: size.width, height: size.height)
            tip = CGPoint(x: anchor.midX, y: content.minY)
        } else if anchor.minX - arrow - size.width >= safe.minX {
            outer = CGRect(x: (anchor.minX - arrow - size.width).rounded(), y: y, width: size.width + arrow, height: size.height)
            content = CGRect(origin: outer.origin, size: size)
            tip = CGPoint(x: content.maxX, y: anchor.midY)
        } else if anchor.maxX + arrow + size.width <= safe.maxX {
            outer = CGRect(x: anchor.maxX.rounded(), y: y, width: size.width + arrow, height: size.height)
            content = CGRect(x: outer.minX + arrow, y: y, width: size.width, height: size.height)
            tip = CGPoint(x: content.minX, y: anchor.midY)
        } else if anchor.contains(safe) {
            // A view that fills the screen has the dialog in the middle, with no arrow.
            content = CGRect(x: x, y: (safe.midY - size.height / 2).rounded(), width: size.width, height: size.height)
            outer = content
        } else {
            // With room on no side it covers the view, placed toward the side where most of it would show.
            let room = max(anchor.minY - safe.minY, safe.maxY - anchor.maxY) - 10 - arrow
            let leading = anchor.minX - safe.minX, trailing = safe.maxX - anchor.maxX
            let beside = max(leading, trailing) - 10 - arrow
            var side = x
            if min(beside, size.width) * size.height > size.width * min(room, size.height) {
                side = leading >= trailing ? max(safe.minX + 10, anchor.minX - arrow - size.width).rounded()
                    : min(safe.maxX - 10 - size.width, anchor.maxX + arrow).rounded()
            }
            content = CGRect(x: side, y: safe.minY + 10, width: size.width, height: size.height)
            outer = content
        }
    }
}

extension UIColor {
    fileprivate static func dialogPlate(light: CGFloat) -> UIColor {
        UIColor { traits in
            UIColor(white: traits.userInterfaceStyle == .dark ? 0.17 : light, alpha: 1)
        }
    }
}

// The content of a dialog too tall for the screen. A text or button past its end is not shown.
private final class DialogScroll: UIScrollView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = false
    }
    required init?(coder: NSCoder) { nashiUnimplemented("DialogScroll.init(coder:)") }

    override var contentOffset: CGPoint {
        get { super.contentOffset }
        set {
            super.contentOffset = newValue
            showRows()
        }
    }

    func showRows() {
        for part in subviews where part is UILabel || part is DialogButtonView {
            part.isHidden = !part.frame.intersects(bounds)
        }
    }
}

// A view that only holds or paints.
private final class DialogLayer: UIView {}

// A soft shadow around the plate, painted as rounded rectangles that add up toward it, ever faster
// the nearer they are. It has no edge to keep, so it is painted at a quarter of a point's resolution and stretched.
private final class DialogShadow: UIView {
    init(plate: CGRect, radius: CGFloat, reach: CGFloat, strength: CGFloat, drop: CGFloat) {
        super.init(frame: plate.insetBy(dx: -reach, dy: -reach).offsetBy(dx: 0, dy: drop))
        isUserInteractionEnabled = false
        let steps = 12
        let scale: CGFloat = 0.25
        guard let width = Int(exactly: (bounds.width * scale).rounded(.up)),
              let height = Int(exactly: (bounds.height * scale).rounded(.up)), width > 0, height > 0,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
        context.scaleBy(x: scale, y: scale)
        for step in 1...steps {
            let part = CGFloat(2 * step - 1) / CGFloat(steps * steps)
            context.setFillColor(UIColor(white: 0, alpha: strength * part).cgColor)
            let inset = reach * CGFloat(step) / CGFloat(steps)
            let rect = bounds.insetBy(dx: inset, dy: inset)
            let corner = min(radius + reach - inset, min(rect.width, rect.height) / 2)
            context.addPath(CGPath(roundedRect: rect, cornerWidth: corner, cornerHeight: corner, transform: nil))
            context.fillPath()
        }
        layer.contentsScale = scale
        layer.contents = context.makeImage()
    }
    required init?(coder: NSCoder) { nashiUnimplemented("DialogShadow.init(coder:)") }
}

// Takes the touches around a confirmation dialog; a tap there closes it.
private final class DialogBackdrop: UIView {
    var tapped: () -> Void = {}
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {}
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { tapped() }
}

private final class DialogButtonView: UIView {
    let action: DialogAction
    var tapped: () -> Void = {}
    private var enabled = true
    private var redraw: (Bool) -> Void = { _ in }

    init(action: DialogAction, frame: CGRect) {
        self.action = action
        super.init(frame: frame)
        isAccessibilityElement = true
        accessibilityLabel = action.title
        accessibilityTraits = .button
    }
    required init?(coder: NSCoder) { nashiUnimplemented("DialogButtonView.init(coder:)") }

    func show(_ title: UILabel, redraw: @escaping (Bool) -> Void) {
        self.redraw = redraw
        enabled = action.enabled
        redraw(enabled)
        accessibilityTraits = enabled ? .button : [.button, .notEnabled]
    }

    func setEnabled(_ value: Bool) {
        guard value != enabled else { return }
        enabled = value
        redraw(value)
        accessibilityTraits = value ? .button : [.button, .notEnabled]
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {}
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard enabled, let touch = touches.first, bounds.contains(touch.location(in: self)) else { return }
        tapped()
    }
}

extension UIViewController {
    // Dismisses a presented controller. UIKit's `dismiss` would take only a dialog it presents,
    // and nothing while that dialog is leaving, so the dialog goes first.
    func dismissBelowDialog(_ completion: @escaping @MainActor () -> Void = {}) {
        guard let dialog = presentedViewController as? DialogController else {
            dismiss(animated: false, completion: completion)
            return
        }
        dialog.closing = true
        dialog.dismiss(animated: false)
        RunLoop.main.perform { [self] in
            MainActor.assumeIsolated { dismissBelowDialog(completion) }
        }
    }
}
