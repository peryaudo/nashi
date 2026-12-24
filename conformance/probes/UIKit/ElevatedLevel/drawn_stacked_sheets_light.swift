// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
private func settle(_ window: UIWindow, _ seconds: Double = 0.04) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: seconds)
    window.layoutIfNeeded()
}

@MainActor
private func makeWindow(_ style: UIUserInterfaceStyle) -> UIWindow {
    let scenes = UIApplication.shared.connectedScenes
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    window.overrideUserInterfaceStyle = style
    return window
}

@MainActor
private func keyWindow() -> UIWindow? {
    (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.keyWindow
}

private func rgba(_ color: UIColor) -> [Double] {
    var red: CGFloat = -1, green: CGFloat = -1, blue: CGFloat = -1, alpha: CGFloat = -1
    _ = color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [Double(red), Double(green), Double(blue), Double(alpha)]
}

@MainActor
@discardableResult
private func show(_ modal: UIViewController, from presenter: UIViewController,
                  as style: UIModalPresentationStyle, in window: UIWindow) -> Bool {
    modal.modalPresentationStyle = style
    var done = false
    presenter.present(modal, animated: false) { done = true }
    _ = ProbeRunLoop.run(until: { done }, timeout: 0.2)
    settle(window)
    return done
}

@MainActor
private func hide(_ modal: UIViewController, in window: UIWindow) {
    var done = false
    modal.dismiss(animated: false) { done = true }
    _ = ProbeRunLoop.run(until: { done }, timeout: 0.2)
    settle(window)
}

@MainActor
private func levels(_ controllers: [(String, UIViewController)], _ views: [(String, UIView)],
                    _ window: UIWindow) -> [String: Int] {
    var found = ["window": window.traitCollection.userInterfaceLevel.rawValue]
    for (name, controller) in controllers {
        found[name] = controller.traitCollection.userInterfaceLevel.rawValue
        found[name + "View"] = controller.view.traitCollection.userInterfaceLevel.rawValue
    }
    for (name, view) in views {
        found[name] = view.traitCollection.userInterfaceLevel.rawValue
    }
    return found
}

@MainActor
private func background(_ controller: UIViewController) -> [Double] {
    rgba(UIColor.systemBackground.resolvedColor(with: controller.view.traitCollection))
}

/// The window drawn at one pixel per point, as sRGB bytes.
private struct Drawing {
    let width: Int
    let height: Int
    let rowBytes: Int
    let bytes: [UInt8]

    @MainActor
    init?(_ window: UIWindow) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        format.preferredRange = .standard
        let size = window.bounds.size
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let width = Int(size.width)
        let height = Int(size.height)
        guard let cg = image.cgImage,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else { return nil }
        context.setBlendMode(.copy)
        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        let rowBytes = context.bytesPerRow
        let start = data.assumingMemoryBound(to: UInt8.self)
        self.width = width
        self.height = height
        self.rowBytes = rowBytes
        self.bytes = Array(UnsafeBufferPointer(start: start, count: rowBytes * height))
        withExtendedLifetime(context) {}
    }

    /// The pixel that holds the point.
    func color(_ x: Double, _ y: Double) -> [Double] {
        let column = Int(x), row = Int(y)
        guard column >= 0, column < width, row >= 0, row < height else { return [] }
        let offset = row * rowBytes + column * 4
        return (0..<4).map { (Double(bytes[offset + $0]) / 255 * 1_000_000).rounded() / 1_000_000 }
    }
}

/// Samples inside the presented view and, when there is room, just above its top edge.
@MainActor
private func sample(_ r: Recorder, _ prefix: String, _ presented: UIViewController, _ window: UIWindow) {
    let frame = presented.view.convert(presented.view.bounds, to: window)
    r.record(prefix + "Frame", [Double(frame.minX), Double(frame.minY),
                                Double(frame.width), Double(frame.height)], as: .geometry)
    guard let drawing = Drawing(window) else {
        r.record(prefix + "DrawingAvailable", false)
        return
    }
    let x = Double(frame.midX)
    let inside = [drawing.color(x, Double(frame.minY) + 90),
                  drawing.color(x + 60, Double(frame.midY) + 60),
                  drawing.color(x, Double(frame.maxY) - 40)]
    r.record(prefix + "Inside", inside, as: .sample)
    if frame.minY >= 4 {
        r.record(prefix + "Above", drawing.color(x, Double(frame.minY) - 3), as: .sample)
    } else {
        r.record(prefix + "Above", nil)
    }
}

@MainActor
func probe_UIKit_ElevatedLevel_drawn_stacked_sheets_light(_ r: Recorder) {
    let original = keyWindow()
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        UIView.setAnimationsEnabled(animations)
        original?.makeKey()
    }
    let variants: [(String, UIColor?)] = [("plain", UIColor.systemBackground), ("grouped", UIColor.systemGroupedBackground), ("unset", nil)]
    for (name, color) in variants {
        autoreleasepool {
            let window = makeWindow(.light)
            let root = UIViewController()
            root.view.backgroundColor = .systemBackground
            window.rootViewController = root
            window.makeKeyAndVisible()
            settle(window)
            let make = { () -> UIViewController in
                let controller = UIViewController()
                if let color { controller.view.backgroundColor = color }
                return controller
            }
            let top = make()
            let lower = make()
            _ = show(lower, from: root, as: .pageSheet, in: window)
            _ = show(top, from: lower, as: .pageSheet, in: window)
            r.record(name + "Level", top.view.traitCollection.userInterfaceLevel.rawValue)
            let own = top.view.backgroundColor
            r.record(name + "HasBackground", own != nil)
            if let own {
                r.record(name + "Background", rgba(own.resolvedColor(with: top.view.traitCollection)), as: .color)
            }
            sample(r, name, top, window)
            var done = false
            root.dismiss(animated: false) { done = true }
            _ = ProbeRunLoop.run(until: { done }, timeout: 0.2)
            settle(window)
            window.isHidden = true
            window.rootViewController = nil
        }
    }
}
