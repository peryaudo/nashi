// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var setShown: ((Bool) -> Void)?
}

private struct Presenter: View {
    let journal: Journal
    @State private var shown = false

    var body: some View {
        journal.setShown = { shown = $0 }
        return Color(UIColor(red: 1, green: 0.5, blue: 0, alpha: 1))
            .ignoresSafeArea()
            .sheet(isPresented: $shown) {
                Color(UIColor(red: 0, green: 0.25, blue: 0.75, alpha: 1))
                    .ignoresSafeArea()
            }
    }
}

/// The window drawn at three pixels per point, as sRGB bytes.
private struct Drawing {
    static let scale = 3
    let width: Int
    let height: Int
    let rowBytes: Int
    let bytes: [UInt8]

    @MainActor
    init?(_ window: UIWindow) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = CGFloat(Drawing.scale)
        format.opaque = false
        format.preferredRange = .standard
        let size = window.bounds.size
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let width = Int(size.width) * Drawing.scale
        let height = Int(size.height) * Drawing.scale
        guard let cg = image.cgImage,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else { return nil }
        context.setBlendMode(.copy)
        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        let rowBytes = context.bytesPerRow
        let start = data.assumingMemoryBound(to: UInt8.self)
        bytes = Array(UnsafeBufferPointer(start: start, count: rowBytes * height))
        self.width = width
        self.height = height
        self.rowBytes = rowBytes
        withExtendedLifetime(context) {}
    }

    func pixel(column: Int, row: Int) -> [Double] {
        guard column >= 0, column < width, row >= 0, row < height else { return [] }
        let offset = row * rowBytes + column * 4
        return (0..<4).map { (Double(bytes[offset + $0]) / 255 * 1_000_000).rounded() / 1_000_000 }
    }

    /// The pixel that holds the point.
    func color(_ x: Double, _ y: Double) -> [Double] {
        pixel(column: Int(x * Double(Drawing.scale)), row: Int(y * Double(Drawing.scale)))
    }
}

@MainActor
private func present(_ r: Recorder, style: UIUserInterfaceStyle,
                     observe: (UIWindow, UIViewController, Journal, () -> Void) -> Void) {
    let journal = Journal()
    let host = UIHostingController(rootView: Presenter(journal: journal))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = style
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    let settle = {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.15)
        window.layoutIfNeeded()
    }
    defer {
        journal.setShown?(false)
        settle()
        journal.setShown = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle()
    observe(window, host, journal, settle)
}

@MainActor
private func recordSheet(_ r: Recorder, _ window: UIWindow, _ host: UIViewController) {
    let presented = host.presentedViewController
    r.record("presented", presented != nil)
    if let presented {
        let frame = presented.view.convert(presented.view.bounds, to: window)
        r.record("sheetFrame", [Double(frame.minX), Double(frame.minY),
                                Double(frame.width), Double(frame.height)], as: .geometry)
    }
}

@MainActor
func probe_SwiftUI_Sheet_drawn_dismissed_light(_ r: Recorder) {
    present(r, style: .light) { window, host, journal, settle in
        let strip: [(Double, Double)] = ([1, 10, 20, 30, 40, 50, 55, 59, 61] as [Double]).flatMap { y in
            ([1, 10, 30, 100, 201, 372, 401] as [Double]).map { x in (x, y) }
        }
        let corners: [(Double, Double)] = [(0.5, 62.5), (401.5, 62.5), (0.5, 873.5), (401.5, 873.5),
                                           (8.5, 70.5), (393.5, 70.5), (8.5, 865.5), (393.5, 865.5)]
        let inner: [(Double, Double)] = [(201, 468), (20, 468), (382, 468), (201, 82), (201, 854)]
        let capture = { (phase: String) in
            r.record(phase + "Presented", host.presentedViewController != nil)
            guard let drawing = Drawing(window) else {
                r.record(phase + "DrawingAvailable", false)
                return
            }
            r.record(phase + "StripRGBA", strip.map { drawing.color($0.0, $0.1) }, as: .sample)
            r.record(phase + "CornerRGBA", corners.map { drawing.color($0.0, $0.1) }, as: .sample)
            r.record(phase + "InteriorRGBA", inner.map { drawing.color($0.0, $0.1) }, as: .sample)
        }
        capture("before")
        journal.setShown?(true)
        settle()
        r.record("whilePresented", host.presentedViewController != nil)
        journal.setShown?(false)
        settle()
        capture("after")
    }
}
