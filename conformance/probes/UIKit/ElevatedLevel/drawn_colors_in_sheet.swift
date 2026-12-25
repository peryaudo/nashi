// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private func settle(_ window: UIWindow, _ seconds: Double = 0.03) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: seconds)
    window.layoutIfNeeded()
}

@MainActor
private func keyWindow() -> UIWindow? {
    (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.keyWindow
}

/// A window of the screen's size in the given style, showing the root controller.
@MainActor
private func makeWindow(_ style: UIUserInterfaceStyle, _ root: UIViewController) -> UIWindow {
    let scenes = UIApplication.shared.connectedScenes
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    window.overrideUserInterfaceStyle = style
    window.rootViewController = root
    window.makeKeyAndVisible()
    settle(window)
    return window
}

@MainActor
private func close(_ window: UIWindow) {
    if window.rootViewController?.presentedViewController != nil {
        var done = false
        window.rootViewController?.dismiss(animated: false) { done = true }
        _ = ProbeRunLoop.run(until: { done }, timeout: 0.1)
    }
    window.isHidden = true
    window.rootViewController = nil
}

private func rgba(_ color: UIColor) -> [Double] {
    var red: CGFloat = -1, green: CGFloat = -1, blue: CGFloat = -1, alpha: CGFloat = -1
    _ = color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [red, green, blue, alpha].map { (Double($0) * 1_000_000).rounded() / 1_000_000 }
}

@MainActor
private func level(_ view: UIView) -> Int { view.traitCollection.userInterfaceLevel.rawValue }

@MainActor
private func level(_ controller: UIViewController) -> [Int] {
    [controller.traitCollection.userInterfaceLevel.rawValue,
     controller.viewIfLoaded?.traitCollection.userInterfaceLevel.rawValue ?? -9]
}

@MainActor
private func resolved(_ color: UIColor, _ view: UIView) -> [Double] {
    rgba(color.resolvedColor(with: view.traitCollection))
}

@MainActor
@discardableResult
private func show(_ modal: UIViewController, from presenter: UIViewController,
                  as style: UIModalPresentationStyle, in window: UIWindow) -> Bool {
    modal.modalPresentationStyle = style
    var done = false
    presenter.present(modal, animated: false) { done = true }
    _ = ProbeRunLoop.run(until: { done }, timeout: 0.15)
    settle(window)
    return done
}

@MainActor
private func hide(_ modal: UIViewController, in window: UIWindow) {
    var done = false
    modal.dismiss(animated: false) { done = true }
    _ = ProbeRunLoop.run(until: { done }, timeout: 0.15)
    settle(window)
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

@MainActor
private func frame(_ view: UIView, _ window: UIWindow) -> [Double] {
    let rect = view.convert(view.bounds, to: window)
    return [rect.minX, rect.minY, rect.width, rect.height].map { Double($0) }
}

/// Two points well inside the presented view, and one just above its top edge when there is one.
@MainActor
private func sample(_ r: Recorder, _ prefix: String, _ view: UIView, _ window: UIWindow) {
    let rect = view.convert(view.bounds, to: window)
    r.record(prefix + "Frame", frame(view, window), as: .geometry)
    guard let drawing = Drawing(window) else {
        r.record(prefix + "DrawingAvailable", false)
        return
    }
    let x = Double(rect.midX), y = Double(rect.midY)
    r.record(prefix + "Inside", [drawing.color(x - 40, y - 30), drawing.color(x + 60, y + 60)], as: .sample)
    if rect.minY >= 4 {
        r.record(prefix + "Above", drawing.color(x, Double(rect.minY) - 3), as: .sample)
    } else {
        r.record(prefix + "Above", nil)
    }
}

private final class Filled: UIView {
    override func draw(_ rect: CGRect) {
        let context = UIGraphicsGetCurrentContext()
        UIColor.secondarySystemBackground.setFill()
        context?.fill(CGRect(x: 0, y: 0, width: bounds.width / 2, height: bounds.height))
        UIColor.tertiarySystemFill.setFill()
        context?.fill(CGRect(x: bounds.width / 2, y: 0, width: bounds.width / 2, height: bounds.height))
    }
}

private final class Page: UIViewController {
    let filled = Filled(frame: CGRect(x: 20, y: 100, width: 200, height: 40))
    let layerBox = CALayer()
    var swatches: [UIView] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .secondarySystemGroupedBackground
        filled.isOpaque = false
        view.addSubview(filled)
        layerBox.frame = CGRect(x: 20, y: 160, width: 200, height: 40)
        layerBox.backgroundColor = UIColor.tertiarySystemBackground.cgColor
        view.layer.addSublayer(layerBox)
        let colors: [UIColor] = [.tertiarySystemGroupedBackground, .systemFill, .separator,
                                 .opaqueSeparator, .secondaryLabel, .quaternarySystemFill]
        for (index, color) in colors.enumerated() {
            let swatch = UIView(frame: CGRect(x: 20, y: 220 + index * 50, width: 200, height: 40))
            swatch.backgroundColor = color
            view.addSubview(swatch)
            swatches.append(swatch)
        }
    }
}

@MainActor
func probe_UIKit_ElevatedLevel_drawn_colors_in_sheet(_ r: Recorder) {
    let original = keyWindow()
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        UIView.setAnimationsEnabled(animations)
        original?.makeKey()
    }
    let saved = UITraitCollection.current
    UITraitCollection.current = UITraitCollection(userInterfaceStyle: .light)
    defer { UITraitCollection.current = saved }
    for (name, style) in [("light", UIUserInterfaceStyle.light), ("dark", .dark)] {
        autoreleasepool {
            let root = UIViewController()
            let window = makeWindow(style, root)
            let page = Page()
            show(page, from: root, as: .pageSheet, in: window)
            let origin = page.view.convert(CGPoint.zero, to: window)
            if let drawing = Drawing(window) {
                let x = Double(origin.x), y = Double(origin.y)
                var found = [drawing.color(x + 60, y + 120), drawing.color(x + 170, y + 120),
                             drawing.color(x + 60, y + 180)]
                for index in 0..<page.swatches.count {
                    found.append(drawing.color(x + 60, y + 240 + Double(index) * 50))
                }
                found.append(drawing.color(x + 300, y + 180))
                r.record(name + "Drawn", found, as: .sample)
            }
            if let taken = page.layerBox.backgroundColor {
                r.record(name + "LayerColor", rgba(UIColor(cgColor: taken)), as: .color)
            }
            close(window)
        }
    }
}
