// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit
import Glibc

// A stroked continuous corner costs at most three times what the circular outline of the same size and line
// does, and a picture asked for again is not worked out anew. Costs are processor time of this process.
@main @MainActor struct StrokeCost {
    static func processorTime() -> Double {
        var time = timespec()
        precondition(clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &time) == 0)
        return Double(time.tv_sec) * 1000 + Double(time.tv_nsec) / 1e6
    }

    static func spent(_ work: () -> Void) -> Double {
        let start = processorTime()
        work()
        return processorTime() - start
    }

    /// Reads the pictures of a layer and its sublayers, which paints those no one has read yet, so that a
    /// picture that waits for a reader is painted within the cost, and counts them.
    static func pictures(of layer: CALayer) -> Int {
        (layer.contents == nil ? 0 : 1) + (layer.sublayers ?? []).reduce(0) { $0 + pictures(of: $1) }
    }

    /// The smallest cost of each view over runs that take the views in turn: of painting it in a new
    /// host, and of being asked for it again in a host that has drawn it. A busy machine only adds to a run.
    /// `painted` says that every run had a picture to read both times.
    static func costs(_ views: [AnyView], repetitions: Int = 15) -> [(first: Double, again: Double, painted: Bool)] {
        var least = views.map { _ in (first: Double.infinity, again: Double.infinity, painted: true) }
        for _ in 0..<repetitions {
            for (index, view) in views.enumerated() {
                let host = UIHostingController(rootView: view)
                let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
                window.rootViewController = host
                var read = (first: 0, again: 0)
                let first = spent {
                    window.makeKeyAndVisible()
                    window.layoutIfNeeded()
                    read.first = pictures(of: window.layer)
                }
                let again = spent {
                    host.rootView = view
                    window.layoutIfNeeded()
                    read.again = pictures(of: window.layer)
                }
                window.isHidden = true
                least[index] = (min(least[index].first, first), min(least[index].again, again),
                                least[index].painted && read.first > 0 && read.again > 0)
            }
        }
        return least
    }

    /// The red byte of the view's center.
    static func center(_ view: UIView) -> Int {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { _ in
            _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
        }
        let width = Int(view.bounds.width), height = Int(view.bounds.height)
        guard let cg = image.cgImage,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            preconditionFailure("no pixels")
        }
        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
        return Int(bytes[height / 2 * context.bytesPerRow + width / 2 * 4])
    }

    static func main() {
        let mode = CommandLine.arguments.dropFirst().first
        let measuring = mode == "--measure" || mode == "--measure-cold"
        _ = costs([AnyView(Color.red)])
        var failures: [String] = []
        for (width, height) in [(80.0, 80.0), (360.0, 200.0)] {
            for line in [1.0, 4.0, 24.0] {
                let style = StrokeStyle(lineWidth: line)
                func painted(_ shape: some Shape) -> AnyView {
                    AnyView(shape.stroke(Color.black, style: style).frame(width: width, height: height))
                }
                func outlined(_ shape: some Shape) -> AnyView {
                    AnyView(shape.stroke(style: style).frame(width: width, height: height))
                }
                func compare<S: Shape>(_ name: String, circular: S, continuous: S) {
                    let measured = costs([outlined(circular), painted(continuous), outlined(continuous)],
                                         repetitions: mode == "--measure-cold" ? 1 : 15)
                    if measuring {
                        precondition(measured.allSatisfy(\.painted), "\(name) \(width)x\(height) line \(line): no picture")
                        let circularCost = measured[0].first
                        print(name, width, height, line, circularCost, measured[1].first, measured[2].first,
                              measured[1].first / circularCost, measured[2].first / circularCost)
                        return
                    }
                    let limit = 3 * measured[0].first
                    if !measured[0].painted { failures.append("\(name) circular \(width)x\(height) line \(line): no picture") }
                    for (form, run) in zip(["stroke(_:style:)", "stroke(style:)"], measured.dropFirst()) {
                        let cost = run.first
                        if !run.painted { failures.append("\(name) \(form) \(width)x\(height) line \(line): no picture") }
                        if !(cost <= limit) {
                            failures.append("\(name) \(form) \(width)x\(height) line \(line): \(cost) ms, limit \(limit) ms")
                        }
                    }
                    // Outlines over the limit are slow enough that measuring the rest would outlast the test.
                    precondition(failures.isEmpty, failures.joined(separator: "\n"))
                }
                compare("RoundedRectangle", circular: RoundedRectangle(cornerRadius: 24, style: .circular),
                        continuous: RoundedRectangle(cornerRadius: 24, style: .continuous))
                compare("Capsule", circular: Capsule(style: .circular), continuous: Capsule(style: .continuous))
            }
        }
        if measuring { return }
        // A wide circular stroke is slow to rasterize and a large gradient slow to color, so that
        // working either out anew shows.
        let gradient = LinearGradient(colors: [.red, .blue], startPoint: .top, endPoint: .bottom)
        let pictures = [
            ("color", AnyView(Capsule(style: .circular).stroke(Color.black, lineWidth: 24).frame(width: 80, height: 80))),
            ("gradient", AnyView(Capsule(style: .continuous).stroke(gradient, lineWidth: 4).frame(width: 150, height: 250))),
        ]
        for (name, picture) in pictures {
            let cost = costs([picture])[0]
            if !cost.painted { failures.append("no \(name) picture") }
            if !(cost.again < cost.first / 4) { failures.append("the same \(name) picture again: \(cost.again) ms after \(cost.first) ms") }
        }
        // A kept picture is not shown for another gradient.
        func solid(_ color: Color) -> AnyView {
            AnyView(Rectangle().stroke(LinearGradient(colors: [color, color], startPoint: .top, endPoint: .bottom),
                                       lineWidth: 40).frame(width: 40, height: 40).ignoresSafeArea())
        }
        let host = UIHostingController(rootView: solid(.black))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        window.rootViewController = host
        window.makeKeyAndVisible()
        for (color, gray) in [(Color.black, 0), (Color.white, 255), (Color.black, 0)] {
            host.rootView = solid(color)
            window.layoutIfNeeded()
            let shown = center(host.view)
            if shown != gray { failures.append("a gradient of \(gray) shows \(shown)") }
        }
        precondition(failures.isEmpty, failures.joined(separator: "\n"))
    }
}
