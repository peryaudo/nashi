// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

// Logs the pixels of colored shadows along one row, changing one thing at a time: the width of the
// stroke, the color, what the shadow is composited over and how many shapes cast it. Each line is a
// case and, at eight distances from the shape, the premultiplied red, green, blue and alpha.
let distances: [CGFloat] = [0, 4, 8, 12, 16, 20, 26, 34]

func log(_ text: String) {
    print("NASHI_LAUNCH: \(text)")
    fflush(nil)
}

let cyan = Color.cyan
let black = Color(.sRGB, red: 0, green: 0, blue: 0, opacity: 1)
let gray = Color(.sRGB, red: 0.5, green: 0.5, blue: 0.5, opacity: 1)
let half = Color.cyan.opacity(0.5)
let navy = Color(.sRGB, red: 0.05, green: 0.08, blue: 0.2, opacity: 1)
let dark = Color(.sRGB, red: 0.02, green: 0.03, blue: 0.08, opacity: 1)

enum Shape { case stroke(CGFloat), wide, three, circle, circles }
enum Under { case nothing, white, color, gradient }

/// The shapes of a case: lines down the row's x = 60, a fill that ends there, or circles about (80, 100).
func paths(_ shape: Shape) -> [Path] {
    func line(_ x: CGFloat) -> Path { Path { $0.move(to: CGPoint(x: x, y: 0)); $0.addLine(to: CGPoint(x: x, y: 100)) } }
    func circle(_ d: CGFloat) -> Path { Path(ellipseIn: CGRect(x: 80 - d / 2, y: 100 - d / 2, width: d, height: d)) }
    switch shape {
    case .stroke: return [line(60)]
    case .wide: return [Path(CGRect(x: 0, y: 0, width: 60, height: 100))]
    case .three: return [line(32), line(46), line(60)]
    case .circle: return [circle(130)]
    case .circles: return [circle(130), circle(102), circle(74)]
    }
}

func size(_ shape: Shape) -> CGSize {
    switch shape {
    case .circle, .circles: return CGSize(width: 200, height: 200)
    default: return CGSize(width: 200, height: 100)
    }
}

/// Where the row is sampled: from the line, the edge, or the outermost circle rightward.
func points(_ shape: Shape) -> [CGPoint] {
    switch shape {
    case .circle, .circles: return distances.map { CGPoint(x: 145 + $0, y: 100) }
    default: return distances.map { CGPoint(x: 60 + $0, y: 50) }
    }
}

struct Case {
    var name: String
    var shape: Shape
    var paint: Color
    var shadow: Color
    var under = Under.nothing
    var radius: CGFloat = 12
    var only = false
    var layered = false
    var blur = false
    var view = false
    var each = false
}

func width(_ shape: Shape) -> CGFloat {
    if case .stroke(let w) = shape { return w }
    return 4
}

func paintBackground(_ under: Under, _ size: CGSize, in context: inout GraphicsContext) {
    let all = Path(CGRect(origin: .zero, size: size))
    switch under {
    case .nothing: break
    case .white: context.fill(all, with: .color(.white))
    case .color: context.fill(all, with: .color(navy))
    case .gradient:
        context.fill(all, with: .linearGradient(Gradient(colors: [navy, dark]), startPoint: .zero,
                                                endPoint: CGPoint(x: 0, y: size.height)))
    }
}

func draw(_ item: Case, in context: inout GraphicsContext) {
    for path in paths(item.shape) {
        switch item.shape {
        case .wide: context.fill(path, with: .color(item.paint))
        default: context.stroke(path, with: .color(item.paint), lineWidth: width(item.shape))
        }
    }
}

struct CanvasCase: View {
    let item: Case
    var body: some View {
        Canvas { context, size in
            paintBackground(item.under, size, in: &context)
            if item.blur {
                context.addFilter(.blur(radius: item.radius))
            } else {
                context.addFilter(.shadow(color: item.shadow, radius: item.radius, x: 0, y: 0,
                                          options: item.only ? .shadowOnly : []))
            }
            if item.layered {
                context.drawLayer { layer in draw(item, in: &layer) }
            } else {
                draw(item, in: &context)
            }
        }
        .frame(width: size(item.shape).width, height: size(item.shape).height)
    }
}

struct ViewCase: View {
    let item: Case
    @ViewBuilder func drawn(_ path: Path) -> some View {
        if case .wide = item.shape {
            path.fill(item.paint)
        } else {
            path.stroke(item.paint, lineWidth: width(item.shape))
        }
    }
    var shapes: some View {
        ZStack {
            ForEach(Array(paths(item.shape).enumerated()), id: \.offset) { _, path in
                if item.each {
                    drawn(path).shadow(color: item.shadow, radius: item.radius)
                } else {
                    drawn(path)
                }
            }
        }
        .frame(width: size(item.shape).width, height: size(item.shape).height)
    }
    var body: some View {
        ZStack {
            switch item.under {
            case .nothing: EmptyView()
            case .white: Color.white
            case .color: navy
            case .gradient: LinearGradient(colors: [navy, dark], startPoint: .top, endPoint: .bottom)
            }
            if item.each {
                shapes
            } else {
                shapes.shadow(color: item.shadow, radius: item.radius)
            }
        }
        .frame(width: size(item.shape).width, height: size(item.shape).height)
    }
}

let cases: [Case] = [
    Case(name: "canvas-stroke1-black-alone", shape: .stroke(1), paint: black, shadow: black, only: true),
    Case(name: "canvas-stroke4-black-alone", shape: .stroke(4), paint: black, shadow: black, only: true),
    Case(name: "canvas-stroke12-black-alone", shape: .stroke(12), paint: black, shadow: black, only: true),
    Case(name: "canvas-wide-black-alone", shape: .wide, paint: black, shadow: black, only: true),
    Case(name: "canvas-stroke4-black-alone-white", shape: .stroke(4), paint: black, shadow: black, under: .white, only: true),
    Case(name: "canvas-stroke4-black-alone-radius4", shape: .stroke(4), paint: black, shadow: black, radius: 4, only: true),
    Case(name: "canvas-stroke4-black-alone-radius24", shape: .stroke(4), paint: black, shadow: black, radius: 24, only: true),
    Case(name: "canvas-stroke4-gray-alone", shape: .stroke(4), paint: black, shadow: gray, only: true),
    Case(name: "canvas-stroke4-cyan-alone", shape: .stroke(4), paint: cyan, shadow: cyan, only: true),
    Case(name: "canvas-stroke4-halfcyan-alone", shape: .stroke(4), paint: black, shadow: half, only: true),
    Case(name: "canvas-wide-cyan-alone", shape: .wide, paint: cyan, shadow: cyan, only: true),
    Case(name: "canvas-stroke4-black-shape", shape: .stroke(4), paint: black, shadow: black),
    Case(name: "canvas-stroke4-cyan-shape", shape: .stroke(4), paint: cyan, shadow: cyan),
    Case(name: "canvas-stroke4-cyan-alone-color", shape: .stroke(4), paint: cyan, shadow: cyan, under: .color, only: true),
    Case(name: "canvas-stroke4-cyan-shape-color", shape: .stroke(4), paint: cyan, shadow: cyan, under: .color),
    Case(name: "canvas-stroke4-cyan-shape-gradient", shape: .stroke(4), paint: cyan, shadow: cyan, under: .gradient),
    Case(name: "canvas-three-cyan-shape", shape: .three, paint: cyan, shadow: cyan),
    Case(name: "canvas-three-cyan-shape-layer", shape: .three, paint: cyan, shadow: cyan, layered: true),
    Case(name: "canvas-circle-cyan-gradient", shape: .circle, paint: cyan, shadow: cyan, under: .gradient),
    Case(name: "canvas-circles-cyan-gradient", shape: .circles, paint: cyan, shadow: cyan, under: .gradient),
    Case(name: "canvas-circles-cyan-gradient-layer", shape: .circles, paint: cyan, shadow: cyan, under: .gradient, layered: true),
    Case(name: "canvas-stroke4-black-blur", shape: .stroke(4), paint: black, shadow: black, blur: true),
    Case(name: "view-stroke1-black", shape: .stroke(1), paint: black, shadow: black, view: true),
    Case(name: "view-stroke4-black", shape: .stroke(4), paint: black, shadow: black, view: true),
    Case(name: "view-stroke12-black", shape: .stroke(12), paint: black, shadow: black, view: true),
    Case(name: "view-wide-black", shape: .wide, paint: black, shadow: black, view: true),
    Case(name: "view-stroke4-cyan", shape: .stroke(4), paint: cyan, shadow: cyan, view: true),
    Case(name: "view-stroke4-halfcyan", shape: .stroke(4), paint: black, shadow: half, view: true),
    Case(name: "view-three-cyan", shape: .three, paint: cyan, shadow: cyan, view: true),
    Case(name: "view-circles-cyan-gradient", shape: .circles, paint: cyan, shadow: cyan, under: .gradient, view: true),
    Case(name: "view-circles-cyan-gradient-each", shape: .circles, paint: cyan, shadow: cyan, under: .gradient, view: true, each: true),
]

/// The pixels of a case drawn in a window of its own, at three pixels to a point.
@MainActor
func samples(_ item: Case, scene: UIWindowScene) -> String {
    let content = Group {
        if item.view { ViewCase(item: item) } else { CanvasCase(item: item) }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .ignoresSafeArea()
    let host = UIHostingController(rootView: content)
    let window = UIWindow(windowScene: scene)
    window.frame = CGRect(origin: .zero, size: size(item.shape))
    window.overrideUserInterfaceStyle = .light
    window.backgroundColor = .clear
    window.rootViewController = host
    host.view.backgroundColor = .clear
    window.isHidden = false
    window.layoutIfNeeded()
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
    window.layoutIfNeeded()
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.opaque = false
    format.preferredRange = .standard
    let bounds = host.view.bounds
    let image = UIGraphicsImageRenderer(size: bounds.size, format: format).image { _ in
        _ = host.view.drawHierarchy(in: bounds, afterScreenUpdates: true)
    }
    guard let drawn = image.cgImage,
          let context = CGContext(data: nil, width: drawn.width, height: drawn.height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return "no pixels" }
    context.setBlendMode(.copy)
    context.draw(drawn, in: CGRect(x: 0, y: 0, width: drawn.width, height: drawn.height))
    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
    return points(item.shape).map { point in
        let x = Int(point.x) * 3 + 1, y = Int(point.y) * 3 + 1
        guard x < drawn.width, y < drawn.height else { return "outside" }
        let offset = y * context.bytesPerRow + x * 4
        return (0..<4).map { String(bytes[offset + $0]) }.joined(separator: "/")
    }.joined(separator: " ")
}

@MainActor
func record() {
    guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
        log("no window scene")
        return
    }
    for item in cases { log("\(item.name) \(samples(item, scene: scene))") }
    print("NASHI_LAUNCH_ACTIVE")
    fflush(nil)
}

@main
struct GlowApp: App {
    var body: some Scene {
        WindowGroup {
            Color.white.onAppear { DispatchQueue.main.async { record() } }
        }
    }
}
