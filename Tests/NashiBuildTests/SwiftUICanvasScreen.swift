// SPDX-License-Identifier: Apache-2.0

// The screen of test_canvas_when_seen.py: motion that never ends over a full-screen canvas. Without
// arguments it runs. `-date <seconds>` draws that moment without motion. With `-slow <milliseconds>`
// the renderer takes that long from the first tap on; it prints the date it is given, and each tap is
// printed too. `-clips` draws one canvas of many clips and of images made at their call. `-trap <what>`
// draws one canvas with something that cannot be painted.

import SwiftUI
import UIKit
#if canImport(Glibc)
import Glibc
#endif

private func circles(_ context: inout GraphicsContext, _ size: CGSize, _ time: Double) {
    for index in 0..<150 {
        let phase = Double(index) * 0.37
        let center = CGPoint(x: size.width * (0.5 + 0.45 * sin(time * 0.7 + phase * 3)),
                             y: size.height * (0.5 + 0.45 * cos(time * 0.5 + phase * 5)))
        let radius = 8 + Double(index % 7) * 4
        let path = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius))
        let color = Color(.sRGB, red: Double(index % 5) / 4, green: Double(index % 3) / 2, blue: 0.7, opacity: 0.5)
        switch index % 3 {
        case 0:
            context.fill(path, with: .color(color))
        case 1:
            context.fill(path, with: .linearGradient(Gradient(colors: [color, .yellow.opacity(0.4)]),
                                                     startPoint: CGPoint(x: center.x, y: center.y - radius),
                                                     endPoint: CGPoint(x: center.x, y: center.y + radius)))
        default:
            var layer = context
            layer.addFilter(index % 2 == 0 ? .blur(radius: 3) : .shadow(color: .black.opacity(0.4), radius: 3, x: 2, y: 2))
            layer.fill(path, with: .color(color))
        }
    }
}

private func square(_ color: UIColor) -> Image {
    let side = CGSize(width: 40, height: 40)
    let image = UIGraphicsImageRenderer(size: side).image { context in
        color.setFill()
        context.fill(CGRect(origin: .zero, size: side))
    }
    // With cap insets an image is drawn at the call.
    return Image(uiImage: image.resizableImage(withCapInsets: UIEdgeInsets(top: 1, left: 1, bottom: 1, right: 1),
                                               resizingMode: .stretch))
}

/// Left of the middle, 200 bands of 4 points, each through a clip of its own under one they share.
/// Right of it, images over one another, between two squares, and a mask made of an image.
private func clips(_ context: inout GraphicsContext, _ size: CGSize) {
    func box(_ x: Double, _ y: Double, _ width: Double, _ height: Double) -> Path {
        Path(CGRect(x: x, y: y, width: width, height: height))
    }
    var shared = context
    shared.clip(to: box(0, 0, 201, size.height))
    for index in 0..<200 {
        var band = shared
        band.clip(to: box(0, Double(index * 4), size.width, 4))
        band.fill(box(0, Double(index * 4 - 1), size.width, 6), with: .color(red: Double(index % 2), green: 0, blue: 1))
    }
    context.fill(box(220, 700, 20, 20), with: .color(red: 1, green: 0, blue: 0))
    let squares = [square(.red), square(.green)]
    for index in 0..<40 { context.draw(squares[index % 2], in: CGRect(x: 201, y: 0, width: 201, height: 400)) }
    context.fill(box(260, 700, 20, 20), with: .color(red: 0, green: 0, blue: 1))
    var masked = context
    masked.clip(to: box(201, 0, 74, size.height))
    masked.clipToLayer { layer in layer.draw(squares[0], in: CGRect(x: 250, y: 500, width: 50, height: 50)) }
    for _ in 0..<3 { masked.fill(box(220, 480, 150, 150), with: .color(red: 1, green: 1, blue: 0)) }
}

/// A drawing that Core Graphics here refuses.
private func refused(_ context: inout GraphicsContext, _ what: String) {
    // Finite in points, past the range of numbers in pixels: the control point of a quadratic curve.
    let curve = Path("0 0 m 7e307 0 10 10 q")!
    switch what {
    case "fill":
        context.fill(curve, with: .color(.red))
    case "clip":
        context.clip(to: curve)
    case "wide", "wide blur":
        if what == "wide blur" { context.addFilter(.blur(radius: 3)) }
        context.fill(Path(CGRect(x: 0, y: 0, width: 6000, height: 100)), with: .color(.red))
    default:
        // An image of four inks.
        let inks = CGImage(width: 4, height: 4, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 16,
                           space: CGColorSpaceCreateDeviceCMYK(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
                           provider: CGDataProvider(data: Data(count: 64) as CFData)!, decode: nil,
                           shouldInterpolate: false, intent: .defaultIntent)!
        context.draw(Image(uiImage: UIImage(cgImage: inks)), in: CGRect(x: 0, y: 0, width: 40, height: 40))
    }
}

private struct Backdrop: View {
    let fixed: Double?
    let delay: Int
    var body: some View {
        if let fixed {
            Canvas { context, size in circles(&context, size, fixed) }
        } else {
            TimelineView(.animation) { timeline in
                Canvas { context, size in
                    if delay > 0 {
                        usleep(useconds_t(delay * 1000))
                        print("pass \(timeline.date.timeIntervalSinceReferenceDate)")
                        fflush(nil)
                    }
                    circles(&context, size, timeline.date.timeIntervalSinceReferenceDate)
                }
            }
        }
    }
}

private let picture: UIImage = UIGraphicsImageRenderer(size: CGSize(width: 402, height: 100)).image { context in
    for column in 0..<20 {
        UIColor(red: CGFloat(column) / 20, green: 0.5, blue: 1 - CGFloat(column) / 20, alpha: 0.8).setFill()
        context.fill(CGRect(x: CGFloat(column) * 402 / 20, y: 0, width: 402 / 20, height: 100))
    }
}

private struct Screen: View {
    let fixed: Double?
    let delay: Int
    @State private var bobbed = false
    @State private var taps = 0
    var body: some View {
        ZStack {
            Backdrop(fixed: fixed, delay: taps > 0 ? delay : 0).ignoresSafeArea()
            VStack {
                Image(uiImage: picture)
                    .resizable()
                    .frame(height: 100)
                    .offset(y: fixed.map { sin($0) * 10 } ?? (bobbed ? 10 : -10))
                    .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: bobbed)
                Spacer()
                Button {
                    taps += 1
                    if delay > 0 {
                        print("tapped")
                        fflush(nil)
                    }
                } label: {
                    Text("Taps \(taps)")
                        .accessibilityLabel("Taps \(taps)")
                        .foregroundStyle(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                        .background(Capsule().fill(.blue))
                        .shadow(radius: 6)
                }
            }
            .padding(.vertical, 40)
        }
        .onAppear { if fixed == nil { bobbed = true } }
    }
}

@main
struct CanvasScreenApp: App {
    private let clipped = CommandLine.arguments.contains("-clips")
    private let trap: String?
    private let fixed: Double?
    private let delay: Int
    init() {
        let arguments = CommandLine.arguments
        func value(_ name: String) -> String? {
            arguments.firstIndex(of: name).map { arguments[$0 + 1] }
        }
        fixed = value("-date").map { Double($0)! }
        delay = value("-slow").map { Int($0)! } ?? 0
        trap = value("-trap")
    }
    var body: some Scene {
        WindowGroup {
            if let trap {
                // Wider than Core Graphics here draws into; or, at 5460 points, only with a blur's reach.
                Canvas { context, _ in refused(&context, trap) }
                    .frame(width: trap == "wide" ? 6000 : trap == "wide blur" ? 5460 : nil, height: 100)
            } else if clipped {
                Canvas { context, size in clips(&context, size) }.ignoresSafeArea()
            } else {
                Screen(fixed: fixed, delay: delay)
            }
        }
    }
}
