// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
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

/// Red where the traits are at the elevated level, blue at the base level, green otherwise, so
/// that the drawing tells which level the SwiftUI content resolves its colors with.
private func markedColor() -> UIColor {
    UIColor { traits in
        switch traits.userInterfaceLevel {
        case .elevated: return UIColor(red: 1, green: 0, blue: 0, alpha: 1)
        case .base: return UIColor(red: 0, green: 0, blue: 1, alpha: 1)
        default: return UIColor(red: 0, green: 1, blue: 0, alpha: 1)
        }
    }
}

private struct Content: View {
    let fill: UIColor?

    var body: some View {
        let base = Color.clear.frame(maxWidth: .infinity, maxHeight: .infinity)
        if let fill {
            base.background(Color(uiColor: fill))
        } else {
            base
        }
    }
}

private struct Lower: View {
    let marked: Bool
    let fill: UIColor?
    @State private var shown = true

    var body: some View {
        Content(fill: fill)
            .fullScreenCover(isPresented: $shown) {
                Content(fill: fill)
            }
    }
}

private struct Presenter: View {
    let marked: Bool
    let fill: UIColor?
    @State private var shown = true

    var body: some View {
        Content(fill: marked ? fill : nil)
            .sheet(isPresented: $shown) {
                Lower(marked: marked, fill: fill)
            }
    }
}

@MainActor
func probe_UIKit_ElevatedLevel_swiftui_cover_over_sheet_light(_ r: Recorder) {
    let original = keyWindow()
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        UIView.setAnimationsEnabled(animations)
        original?.makeKey()
    }
    let variants: [(String, UIColor?)] = [("unfilled", nil), ("filled", UIColor.systemBackground), ("marked", markedColor())]
    for (name, fill) in variants {
        autoreleasepool {
            let host = UIHostingController(rootView: Presenter(marked: name == "marked", fill: fill))
            let window = makeWindow(.light)
            window.rootViewController = host
            window.makeKeyAndVisible()
            settle(window)
            _ = ProbeRunLoop.run(until: { host.presentedViewController?.presentedViewController != nil }, timeout: 0.15)
            settle(window, 0.05)
            var chain: [UIViewController] = []
            var next = host.presentedViewController
            while let controller = next, chain.count < 4 {
                chain.append(controller)
                next = controller.presentedViewController
            }
            r.record(name + "Presenter", [host.traitCollection.userInterfaceLevel.rawValue,
                                          host.view.traitCollection.userInterfaceLevel.rawValue])
            r.record(name + "Controllers", chain.map { $0.traitCollection.userInterfaceLevel.rawValue })
            r.record(name + "ControllerViews", chain.map { $0.view.traitCollection.userInterfaceLevel.rawValue })
            r.record(name + "Window", window.traitCollection.userInterfaceLevel.rawValue)
            if let top = chain.last {
                sample(r, name, top, window)
            }
            var done = false
            host.dismiss(animated: false) { done = true }
            _ = ProbeRunLoop.run(until: { done }, timeout: 0.1)
            settle(window)
            window.isHidden = true
            window.rootViewController = nil
        }
    }
}
