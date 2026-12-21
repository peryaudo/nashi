// SPDX-License-Identifier: Apache-2.0

#if canImport(UIKit)
import Foundation
import UIKit

/// Carries a view into the main-actor closure of a call that the probe makes on the main thread.
private struct MainThreadValue<Value>: @unchecked Sendable {
    let value: Value
}

extension Recorder {
    /// Records a running hierarchy in its current geometry, using the snapshot schema.
    @MainActor
    public func snapshotCurrent(_ key: String, _ view: UIView) {
        view.layoutIfNeeded()
        stopOnError { try recordSnapshot(key, root: snapshotNode(of: view, coordinateView: view.window ?? view)) }
    }

    /// Records the structure of the hierarchy under `view` after giving it `size` and laying it out.
    /// Call on the main thread. What is recorded is listed in `conformance/ProbeKit/README.md`.
    /// A size that is not finite, is negative, or has a side above 10,000 points stops the probe,
    /// and so does a root view whose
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
            return snapshotNode(of: view, coordinateView: view.window ?? view)
        }
        guard let root = root else {
            probeKitFailure("snapshot(\"\(key)\"): the root view has a transform, so its frame is not defined")
        }
        stopOnError { try recordSnapshot(key, root: root) }
    }

    /// Lays out the view and records the premultiplied RGBA of each point, in input order.
    /// Points are relative to the top left of the view, at one pixel per point.
    public func samples(_ key: String, _ view: UIView, size: CGSize, points: [CGPoint]) {
        let bitmap = stopOnError {
            try SampleBitmap(width: Double(size.width), height: Double(size.height), key: key)
        }
        guard !points.isEmpty else {
            probeKitFailure("samples(\"\(key)\"): at least one point is required")
        }
        let pixels = stopOnError {
            try points.map { try bitmap.pixel(x: Double($0.x), y: Double($0.y), key: key) }
        }
        let carried = MainThreadValue(value: view)
        let colors = MainActor.assumeIsolated { () -> [[Double]] in
            let view = carried.value
            guard CATransform3DIsIdentity(view.layer.transform) else {
                probeKitFailure("samples(\"\(key)\"): the root view has a transform, so its frame is not defined")
            }
            view.frame = CGRect(origin: view.frame.origin, size: size)
            view.setNeedsLayout()
            view.layoutIfNeeded()

            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let info = CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue
            guard let context = CGContext(data: nil, width: bitmap.width, height: bitmap.height,
                                          bitsPerComponent: 8, bytesPerRow: bitmap.width * 4,
                                          space: colorSpace, bitmapInfo: info),
                  let data = context.data else {
                probeKitFailure("samples(\"\(key)\"): could not allocate the bitmap")
            }
            context.clear(CGRect(x: 0, y: 0, width: bitmap.width, height: bitmap.height))
            context.translateBy(x: 0, y: CGFloat(bitmap.height))
            context.scaleBy(x: 1, y: -1)
            context.translateBy(x: -view.bounds.minX, y: -view.bounds.minY)
            view.layer.render(in: context)

            return withExtendedLifetime(context) {
                pixels.map { pixel in
                    let offset = pixel.row * context.bytesPerRow + pixel.column * 4
                    let bytes = data.advanced(by: offset).assumingMemoryBound(to: UInt8.self)
                    return (0..<4).map { Double(bytes[$0]) / 255 }
                }
            }
        }
        record(key, colors, as: .sample)
    }

    #if !NASHI_TARGET_PROBE_HOST
    /// Renders `view` offscreen to a PNG kept under `key`. Call on the main thread.
    /// Screenshots are for people to look at and never decide pass or fail. A view whose bounds
    /// have no area, are not finite, or have a side above 2,048 points stops the probe.
    public func screenshot(_ key: String, _ view: UIView) {
        let carried = MainThreadValue(value: view)
        let bounds = MainActor.assumeIsolated { carried.value.bounds }
        stopOnError { try Recorder.check(screenshotBounds: rect(bounds), key: key) }
        let png = MainActor.assumeIsolated { () -> Data in
            let view = carried.value
            let renderer = UIGraphicsImageRenderer(bounds: bounds)
            return renderer.pngData { context in
                view.layer.render(in: context.cgContext)
            }
        }
        stopOnError { try appendScreenshot(key: key, png: png) }
    }
    #endif
}

@MainActor
private func snapshotNode(of view: UIView, coordinateView: UIView) -> SnapshotNode {
    // The subviews are read first: reading a button's title label below may create that label.
    let children = view.subviews.map { snapshotNode(of: $0, coordinateView: coordinateView) }
    #if NASHI_TARGET_PROBE_HOST
    let text: SnapshotText?
    if let label = view as? UILabel {
        text = SnapshotText(string: label.text, pointSize: Double(label.font.pointSize))
    } else {
        text = nil
    }
    #else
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
    #endif
    let layer = view.layer
    let t = layer.transform
    #if NASHI_TARGET_PROBE_HOST
    let elements: [SnapshotAccessibility]? = nil
    let accessible = view.isAccessibilityElement ? SnapshotAccessibility(
        label: view.accessibilityLabel, value: view.accessibilityValue,
        traits: view.accessibilityTraits.rawValue, frame: rect(view.accessibilityFrame)) : nil
    #else
    var elements: [SnapshotAccessibility]?
    var accessible: SnapshotAccessibility?
    if let listed = view.accessibilityElements {
        var found: [SnapshotAccessibility] = []
        for case let element as NSObject in listed {
            found.append(accessibility(of: element))
        }
        elements = found
    }
    accessible = view.isAccessibilityElement ? accessibility(of: view) : nil
    #endif
    return SnapshotNode(
        className: String(describing: type(of: view)),
        frame: rect(view.frame),
        bounds: rect(view.bounds),
        rootFrame: rect(view.convert(view.bounds, to: coordinateView)),
        isHidden: view.isHidden,
        alpha: Double(view.alpha),
        backgroundColor: rgba(view.backgroundColor, view: view),
        tintColor: rgba(view.tintColor, view: view),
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
        accessibility: accessible,
        accessibilityElements: elements,
        children: children)
}

#if !NASHI_TARGET_PROBE_HOST
@MainActor
private func accessibility(of element: NSObject) -> SnapshotAccessibility {
    SnapshotAccessibility(
        label: element.accessibilityLabel,
        value: element.accessibilityValue,
        traits: element.accessibilityTraits.rawValue,
        frame: rect(element.accessibilityFrame))
}

#endif

private func rect(_ r: CGRect) -> [Double] {
    [Double(r.origin.x), Double(r.origin.y), Double(r.size.width), Double(r.size.height)]
}

@MainActor
private func rgba(_ color: UIColor?, view: UIView) -> SnapshotColor {
    guard let color = color else { return .absent }
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    #if !NASHI_TARGET_PROBE_HOST
    let resolved = color.resolvedColor(with: view.traitCollection)
    #else
    let resolved = color
    #endif
    guard resolved.getRed(&r, green: &g, blue: &b, alpha: &a) else { return .unconvertible }
    return .rgba([Double(r), Double(g), Double(b), Double(a)])
}
#endif
