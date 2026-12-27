// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
internal import NashiRuntime

// Public descendants of the single-line editing overlay (docs/spec/UIKit/FieldEditingViews.md).
@MainActor internal final class FieldEditingViews: UIView {
    static let inactiveHandleColor = UIColor(red: 0.078, green: 0.435, blue: 0.882, alpha: 1)

    private let caretHolder = FieldEditingContainer()
    private let caret = UIView(frame: .zero)
    private let leadingHandle = FieldSelectionHandle()
    private let trailingHandle = FieldSelectionHandle()
    private let accessories = FieldEditingContainer()
    private let accessoryAnchor = FieldEditingContainer()

    init() {
        super.init(frame: .zero)
        isUserInteractionEnabled = false

        addSubview(caretHolder)
        caretHolder.addSubview(caret)

        addSubview(leadingHandle)
        addSubview(trailingHandle)

        addSubview(accessories)
        accessories.addSubview(accessoryAnchor)
        let empty = UIView(frame: .zero)
        let hidden = UIView(frame: .zero)
        hidden.isHidden = true
        empty.addSubview(hidden)
        accessoryAnchor.addSubview(empty)
    }

    required init?(coder: NSCoder) { nashiUnimplemented("UIView.init(coder:)") }

    func update(in area: CGRect, tint: UIColor?, selection: Range<Int>?) {
        frame = area
        caretHolder.isHidden = selection?.isEmpty != true
        accessories.frame = bounds
        accessories.isHidden = selection == nil
        let showsHandles = selection?.isEmpty == false
        leadingHandle.isHidden = !showsHandles
        trailingHandle.isHidden = !showsHandles
        caret.backgroundColor = tint
    }

    func placeCaret(_ rect: CGRect, accessoryY: CGFloat) {
        guard rect.minX.isFinite, rect.minY.isFinite, accessoryY.isFinite else { return }
        let local = rect.offsetBy(dx: -frame.minX, dy: -frame.minY)
        caretHolder.frame = local.integral
        caret.frame = CGRect(x: local.minX - caretHolder.frame.minX, y: 0,
                             width: local.width, height: local.height)
        accessoryAnchor.frame.origin = CGPoint(x: local.midX, y: accessoryY - frame.minY)
    }

    func placeHandles(from start: CGFloat, to end: CGFloat,
                      top: CGFloat, height: CGFloat, tint: UIColor?) {
        guard start.isFinite, end.isFinite, top.isFinite, height.isFinite else { return }
        let base = frame.origin
        let y = top - base.y
        leadingHandle.place(at: CGPoint(x: start - base.x, y: y), height: height, lower: false, tint: tint)
        trailingHandle.place(at: CGPoint(x: end - base.x, y: y), height: height, lower: true, tint: tint)
    }

    func placeInactiveHandles(in area: CGRect) {
        let point = CGPoint(x: area.minX - frame.minX, y: area.minY - frame.minY)
        leadingHandle.setInactive(at: point)
        trailingHandle.setInactive(at: point)
    }
}

@MainActor private final class FieldEditingContainer: UIView {
    init() { super.init(frame: .zero) }
    required init?(coder: NSCoder) { nashiUnimplemented("UIView.init(coder:)") }
}

@MainActor private final class FieldSelectionHandle: UIView {
    private let stem = UIView(frame: CGRect(x: 0, y: 0, width: insertionPointWidth, height: 0))
    private let knob = UIView(frame: CGRect(x: -7.25, y: -13.5, width: 16.5, height: 16.5))

    init() {
        super.init(frame: .zero)
        isHidden = true
        tintColor = FieldEditingViews.inactiveHandleColor
        stem.backgroundColor = FieldEditingViews.inactiveHandleColor
        knob.backgroundColor = FieldEditingViews.inactiveHandleColor
        knob.layer.cornerRadius = knob.bounds.width / 2
        addSubview(stem)
        addSubview(knob)
    }
    required init?(coder: NSCoder) { nashiUnimplemented("UIView.init(coder:)") }

    func setInactive(at point: CGPoint) {
        if stem.frame.height == 0 { frame.origin = point }
    }

    func place(at point: CGPoint, height: CGFloat, lower: Bool, tint: UIColor?) {
        frame.origin = point
        stem.frame.size.height = height
        stem.layer.cornerRadius = insertionPointWidth / 2
        knob.frame.origin.y = lower ? height - 3 : -13.5
        tintColor = tint
        stem.backgroundColor = tint
        knob.backgroundColor = tint
    }
}
