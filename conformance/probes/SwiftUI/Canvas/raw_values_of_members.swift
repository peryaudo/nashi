// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
    var values: [String: [Double]] = [:]
    var renders = 0
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                Color.clear.preference(key: Frames.self, value: [name: [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
                ]])
            }
        }
    }
}

private func paint(_ red: Double, _ green: Double, _ blue: Double, _ alpha: Double = 1) -> Color {
    Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
}

private func ink(_ red: Double, _ green: Double, _ blue: Double, _ alpha: Double = 1) -> GraphicsContext.Shading {
    .color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
}

private func box(_ x: Double, _ y: Double, _ width: Double, _ height: Double) -> Path {
    Path(CGRect(x: x, y: y, width: width, height: height))
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

private func matrix(_ t: CGAffineTransform) -> [Double] {
    [Double(t.a), Double(t.b), Double(t.c), Double(t.d), Double(t.tx), Double(t.ty)]
}

// Sample points are relative to the point (40, 160) of the window, where the content starts.
@MainActor
private func capture(_ r: Recorder, _ label: String, _ view: UIView, _ points: [(Int, Int)]) {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width)
    let height = Int(size.height)
    guard let cg = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record(label + "PixelsAvailable", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(cg, in: CGRect(origin: .zero, size: size))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    let values = points.map { dx, dy -> [Double] in
        let x = 40 + dx
        let y = 160 + dy
        guard x >= 0, x < width, y >= 0, y < height else { return [] }
        let offset = y * context.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record(label + "Samples", values, as: .sample)
    withExtendedLifetime(context) {}
}

@MainActor
private final class Stage {
    let journal: Journal
    let host: UIHostingController<AnyView>
    let window: UIWindow

    init<V: View>(_ content: V, journal: Journal, style: UIUserInterfaceStyle = .light) {
        self.journal = journal
        let root = content
            .padding(.leading, 40).padding(.top, 160)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .ignoresSafeArea()
            .environment(\.locale, Locale(identifier: "en_US"))
            .onPreferenceChange(Frames.self) { journal.frames = $0 }
        host = UIHostingController(rootView: AnyView(root))
        window = UIWindow(frame: UIScreen.main.bounds)
        window.overrideUserInterfaceStyle = style
        window.rootViewController = host
        window.makeKeyAndVisible()
        settle()
    }

    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        window.layoutIfNeeded()
    }

    func close() {
        window.isHidden = true
        window.rootViewController = nil
    }
}

@MainActor
private func report(_ r: Recorder, _ label: String, _ journal: Journal) {
    if !journal.frames.isEmpty { r.record(label + "Frames", journal.frames, as: .geometry) }
    for key in journal.values.keys.sorted() {
        r.record(label + "_" + key, journal.values[key] ?? [])
    }
}

@MainActor
private func show<V: View>(_ r: Recorder, _ content: V, journal: Journal = Journal(),
                           points: [(Int, Int)] = [], style: UIUserInterfaceStyle = .light,
                           label: String = "shown") {
    let stage = Stage(content, journal: journal, style: style)
    defer { stage.close() }
    report(r, label, journal)
    if !points.isEmpty { capture(r, label, stage.host.view, points) }
}

@MainActor
private func canvas(_ r: Recorder, width: Double = 100, height: Double = 100,
                    points: [(Int, Int)] = [], style: UIUserInterfaceStyle = .light,
                    label: String = "shown", journal: Journal = Journal(),
                    _ render: @escaping (inout GraphicsContext, CGSize) -> Void) {
    let view = Canvas { context, size in
        journal.values["rendererSize"] = [Double(size.width), Double(size.height)]
        render(&context, size)
    }
    .frame(width: width, height: height)
    .measured("canvas")
    show(r, view, journal: journal, points: points, style: style, label: label)
}

@MainActor
func probe_SwiftUI_Canvas_raw_values_of_members(_ r: Recorder) {
    do {
    let blendModes: [GraphicsContext.BlendMode] = [
        .normal, .darken, .multiply, .colorBurn, .plusDarker, .lighten, .screen, .colorDodge, .plusLighter,
        .overlay, .softLight, .hardLight, .difference, .exclusion, .hue, .saturation, .color, .luminosity,
        .clear, .copy, .sourceIn, .sourceOut, .sourceAtop, .destinationOver, .destinationIn, .destinationOut, .destinationAtop, .xor,
    ]
    r.record("blendModes", blendModes.map { Int($0.rawValue) })
    r.record("clipOptions", [GraphicsContext.ClipOptions(), .inverse].map { Int($0.rawValue) })
    r.record("gradientOptions", [GraphicsContext.GradientOptions(), .repeat, .mirror, .linearColor].map { Int($0.rawValue) })
    r.record("filterOptions", [GraphicsContext.FilterOptions(), .linearColor].map { Int($0.rawValue) })
    r.record("blurOptions", [GraphicsContext.BlurOptions(), .opaque, .dithersResult].map { Int($0.rawValue) })
    r.record("shadowOptions", [GraphicsContext.ShadowOptions(), .shadowAbove, .shadowOnly, .invertsAlpha, .disablesGroup].map { Int($0.rawValue) })
    let rawTypes: [String] = [
        String(describing: type(of: GraphicsContext.BlendMode.normal.rawValue)),
        String(describing: type(of: GraphicsContext.ClipOptions.inverse.rawValue)),
        String(describing: type(of: GraphicsContext.GradientOptions.repeat.rawValue)),
        String(describing: type(of: GraphicsContext.FilterOptions.linearColor.rawValue)),
        String(describing: type(of: GraphicsContext.BlurOptions.opaque.rawValue)),
        String(describing: type(of: GraphicsContext.ShadowOptions.shadowOnly.rawValue)),
    ]
    r.record("rawTypes", rawTypes)
    r.record("unknownBlend", Int(GraphicsContext.BlendMode(rawValue: 1000).rawValue))
    r.record("unknownClip", Int(GraphicsContext.ClipOptions(rawValue: 1000).rawValue))
    r.record("union", Int(GraphicsContext.GradientOptions([.repeat, .linearColor]).rawValue))
    r.record("modeEquality", [ColorRenderingMode.nonLinear == .nonLinear, ColorRenderingMode.linear == .extendedLinear])
    r.record("modeCount", Set<ColorRenderingMode>([.nonLinear, .linear, .extendedLinear, .linear]).count)
    }
    do {
    let angles: [Angle] = [Angle(), .zero, Angle(degrees: 90), Angle(radians: Double.pi), .degrees(-450), .radians(1)]
    r.record("degrees", angles.map(\.degrees))
    r.record("radians", angles.map(\.radians))
    r.record("equalZero", angles.map { $0 == Angle.zero })
    r.record("belowRight", angles.map { $0 < Angle(degrees: 90) })
    var changed = Angle(degrees: 10)
    changed.degrees = 180
    r.record("afterDegrees", [changed.degrees, changed.radians])
    changed.radians = 1
    r.record("afterRadians", [changed.degrees, changed.radians])
    r.record("hashedCount", Set([Angle(degrees: 180), Angle(radians: Double.pi), Angle(degrees: 0), Angle()]).count)
    }
}
