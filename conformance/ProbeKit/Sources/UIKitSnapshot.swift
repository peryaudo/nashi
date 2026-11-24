// SPDX-License-Identifier: Apache-2.0

#if canImport(UIKit)
import Foundation
import UIKit

/// Carries a view into the main-actor closure of a call that the probe makes on the main thread.
private struct MainThreadValue<Value>: @unchecked Sendable {
    let value: Value
}

extension Recorder {
    /// Records the structure of the hierarchy under `view` after giving it `size` and laying it out.
    /// Call on the main thread. What is recorded is listed in `conformance/ProbeKit/README.md`.
    /// A size that is not finite or is negative stops the probe, and so does a root view whose
    /// transform is not the identity, because the frame of such a view is not defined; put it in
    /// a container and take the snapshot of the container.
    public func snapshot(_ key: String, _ view: UIView, size: CGSize) {
        stopOnError { try Recorder.check(snapshotSize: Double(size.width), Double(size.height), key: key) }
        let carried = MainThreadValue(value: view)
        let root = MainActor.assumeIsolated { () -> SnapshotNode? in
            let view = carried.value
            guard CATransform3DIsIdentity(view.layer.transform) else { return nil }
            view.frame = CGRect(origin: view.frame.origin, size: size)
            view.setNeedsLayout()
            view.layoutIfNeeded()
            return snapshotNode(of: view, root: view)
        }
        guard let root = root else {
            probeKitFailure("snapshot(\"\(key)\"): the root view has a transform, so its frame is not defined")
        }
        stopOnError { try recordSnapshot(key, root: root) }
    }

    /// Renders `view` offscreen to a PNG kept under `key`. Call on the main thread.
    /// Screenshots are for people to look at and never decide pass or fail. A view whose bounds
    /// have no area, or are not finite, cannot be rendered and stops the probe.
    public func screenshot(_ key: String, _ view: UIView) {
        let carried = MainThreadValue(value: view)
        let rendered = MainActor.assumeIsolated { () -> Data? in
            let view = carried.value
            let bounds = view.bounds
            let width = Double(bounds.size.width)
            let height = Double(bounds.size.height)
            guard width.isFinite, height.isFinite, width > 0, height > 0,
                Double(bounds.origin.x).isFinite, Double(bounds.origin.y).isFinite
            else { return nil }
            let renderer = UIGraphicsImageRenderer(bounds: bounds)
            return renderer.pngData { context in
                view.layer.render(in: context.cgContext)
            }
        }
        guard let png = rendered else {
            probeKitFailure("screenshot(\"\(key)\"): the view's bounds are not finite with a positive width and height")
        }
        stopOnError { try appendScreenshot(key: key, png: png) }
    }
}

@MainActor
private func snapshotNode(of view: UIView, root: UIView) -> SnapshotNode {
    // The subviews are read first: reading a button's title label below may create that label.
    let children = view.subviews.map { snapshotNode(of: $0, root: root) }
    var text: SnapshotText?
    if let label = view as? UILabel {
        text = SnapshotText(string: label.text, pointSize: Double(label.font.pointSize))
    } else if let field = view as? UITextField {
        text = SnapshotText(string: field.text, pointSize: field.font.map { Double($0.pointSize) })
    } else if let textView = view as? UITextView {
        text = SnapshotText(string: textView.text, pointSize: textView.font.map { Double($0.pointSize) })
    } else if let button = view as? UIButton {
        text = SnapshotText(string: button.currentTitle, pointSize: button.titleLabel.map { Double($0.font.pointSize) })
    }
    let layer = view.layer
    let t = layer.transform
    var elements: [SnapshotAccessibility]?
    if let listed = view.accessibilityElements {
        var found: [SnapshotAccessibility] = []
        for case let element as NSObject in listed {
            found.append(accessibility(of: element))
        }
        elements = found
    }
    return SnapshotNode(
        className: String(describing: type(of: view)),
        frame: rect(view.frame),
        bounds: rect(view.bounds),
        rootFrame: rect(view.convert(view.bounds, to: root)),
        isHidden: view.isHidden,
        alpha: Double(view.alpha),
        backgroundColor: rgba(view.backgroundColor, traits: view.traitCollection),
        tintColor: rgba(view.tintColor, traits: view.traitCollection),
        text: text,
        layer: SnapshotLayer(
            position: [Double(layer.position.x), Double(layer.position.y)],
            bounds: rect(layer.bounds),
            transform: [
                t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24,
                t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44,
            ].map { Double($0) },
            cornerRadius: Double(layer.cornerRadius),
            opacity: Double(layer.opacity)),
        accessibility: view.isAccessibilityElement ? accessibility(of: view) : nil,
        accessibilityElements: elements,
        children: children)
}

@MainActor
private func accessibility(of element: NSObject) -> SnapshotAccessibility {
    SnapshotAccessibility(
        label: element.accessibilityLabel,
        value: element.accessibilityValue,
        traits: element.accessibilityTraits.rawValue,
        frame: rect(element.accessibilityFrame))
}

private func rect(_ r: CGRect) -> [Double] {
    [Double(r.origin.x), Double(r.origin.y), Double(r.size.width), Double(r.size.height)]
}

@MainActor
private func rgba(_ color: UIColor?, traits: UITraitCollection) -> SnapshotColor {
    guard let color = color else { return .absent }
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    guard color.resolvedColor(with: traits).getRed(&r, green: &g, blue: &b, alpha: &a) else { return .unconvertible }
    return .rgba([Double(r), Double(g), Double(b), Double(a)])
}
#endif
