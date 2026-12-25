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

/// Red where the traits are at the elevated level, blue at the base level, green otherwise.
private func markedColor() -> UIColor {
    UIColor { traits in
        switch traits.userInterfaceLevel {
        case .elevated: return UIColor(red: 1, green: 0, blue: 0, alpha: 1)
        case .base: return UIColor(red: 0, green: 0, blue: 1, alpha: 1)
        default: return UIColor(red: 0, green: 1, blue: 0, alpha: 1)
        }
    }
}

@MainActor
private final class Log {
    var entries: [String: [Int]] = [:]
    func note(_ key: String, _ traits: UITraitCollection) {
        let level = traits.userInterfaceLevel.rawValue
        if entries[key]?.last != level { entries[key, default: []].append(level) }
    }
}

private final class Marked: UIView {
    var log: Log?
    override func layoutSubviews() {
        super.layoutSubviews()
        log?.note("viewLayout", traitCollection)
    }
}

private struct ViewBox: UIViewRepresentable {
    let log: Log

    func makeUIView(context: Context) -> Marked {
        let view = Marked()
        view.log = log
        view.backgroundColor = markedColor()
        log.note("viewMake", view.traitCollection)
        return view
    }

    func updateUIView(_ view: Marked, context: Context) {
        log.note("viewUpdate", view.traitCollection)
    }
}

private final class Page: UIViewController {
    var log: Log?
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .tertiarySystemBackground
        log?.note("controllerDidLoad", traitCollection)
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        log?.note("controllerWillAppear", traitCollection)
    }
}

private struct ControllerBox: UIViewControllerRepresentable {
    let log: Log

    func makeUIViewController(context: Context) -> Page {
        let page = Page()
        page.log = log
        log.note("controllerMake", page.traitCollection)
        return page
    }

    func updateUIViewController(_ page: Page, context: Context) {
        log.note("controllerUpdate", page.traitCollection)
    }
}

private struct Item: Identifiable {
    let id = 1
}

private struct Content: View {
    let log: Log
    var body: some View {
        VStack(spacing: 0) {
            ViewBox(log: log)
            ControllerBox(log: log)
        }
        .ignoresSafeArea()
    }
}

private struct Presenter: View {
    let kind: String
    let log: Log
    @State private var item: Item? = Item()
    @State private var shown = true

    var body: some View {
        switch kind {
        case "cover":
            Color.clear.fullScreenCover(isPresented: $shown) { Content(log: log) }
        case "medium":
            Color.clear.sheet(isPresented: $shown) {
                Content(log: log).presentationDetents([.medium])
            }
        default:
            Color.clear.sheet(item: $item) { _ in Content(log: log) }
        }
    }
}

@MainActor
func probe_UIKit_ElevatedLevel_representable_in_swiftui_presented(_ r: Recorder) {
    let original = keyWindow()
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        UIView.setAnimationsEnabled(animations)
        original?.makeKey()
    }
    for name in ["item", "cover", "medium"] {
        autoreleasepool {
            let log = Log()
            let host = UIHostingController(rootView: Presenter(kind: name, log: log))
            let window = makeWindow(.dark, host)
            _ = ProbeRunLoop.run(until: { host.presentedViewController != nil }, timeout: 0.1)
            settle(window, 0.05)
            r.record(name + "Log", log.entries)
            if let top = host.presentedViewController {
                r.record(name + "Levels", level(top))
                sample(r, name, top.view, window)
            }
            close(window)
        }
    }
}
