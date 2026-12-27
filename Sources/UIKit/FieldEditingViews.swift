// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
internal import NashiRuntime

// Public descendants of the single-line editing overlay (docs/spec/UIKit/FieldEditingViews.md).
@MainActor internal final class FieldEditingViews: UIView {
    private let caretHolder = FieldEditingContainer()
    private let caret = UIView(frame: .zero)
    private let accessories = FieldEditingContainer()
    private let accessoryAnchor = FieldEditingContainer()

    init() {
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        clipsToBounds = true

        addSubview(caretHolder)
        caretHolder.addSubview(caret)

        let selection = FieldEditingContainer()
        selection.isHidden = true
        addSubview(selection)
        let handleColor = UIColor(red: 0.078, green: 0.435, blue: 0.882, alpha: 1)
        for _ in 0..<2 {
            let handle = FieldEditingContainer()
            handle.isHidden = true
            let stem = UIView(frame: CGRect(x: 0, y: 0, width: insertionPointWidth, height: 0))
            stem.backgroundColor = handleColor
            let knob = UIView(frame: CGRect(x: -7.25, y: -13.5, width: 16.5, height: 16.5))
            knob.backgroundColor = handleColor
            knob.layer.cornerRadius = knob.bounds.width / 2
            handle.addSubview(stem)
            handle.addSubview(knob)
            selection.addSubview(handle)
        }

        addSubview(accessories)
        accessories.addSubview(accessoryAnchor)
        let empty = UIView(frame: .zero)
        let hidden = UIView(frame: .zero)
        hidden.isHidden = true
        empty.addSubview(hidden)
        accessoryAnchor.addSubview(empty)
    }

    required init?(coder: NSCoder) { nashiUnimplemented("UIView.init(coder:)") }

    func update(in area: CGRect, tint: UIColor, focused: Bool) {
        frame = area
        caretHolder.isHidden = true
        accessories.frame = bounds
        accessories.isHidden = !focused
        caret.backgroundColor = tint
    }

    func placeCaret(in area: CGRect, at x: CGFloat, height: CGFloat) {
        let left = ((x - frame.minX) * 2).rounded() / 2
        let top = (area.midY - frame.minY - height / 2).rounded(.down)
        let local = CGRect(x: left, y: top,
                           width: insertionPointWidth, height: height)
        caretHolder.frame = local.integral
        caret.frame = local.offsetBy(dx: -caretHolder.frame.minX, dy: -caretHolder.frame.minY)
        caretHolder.isHidden = false
        accessoryAnchor.frame.origin = CGPoint(x: local.midX, y: local.maxY + 3)
    }
}

@MainActor private final class FieldEditingContainer: UIView {
    init() { super.init(frame: .zero) }
    required init?(coder: NSCoder) { nashiUnimplemented("UIView.init(coder:)") }
}
