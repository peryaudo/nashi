// SPDX-License-Identifier: Apache-2.0
import UIKit
import SwiftUI

// What `View.blur(radius:opaque:)` draws (docs/spec/SwiftUI/ViewBlur.md). At launch each case is
// drawn in a window of its own at three pixels to a point, and the premultiplied red, green, blue
// and alpha at points of one row are logged. The screen holds blurred controls for the scenario's
// taps, with a text that counts what they received.
let width: CGFloat = 320, height: CGFloat = 240
/// The content of a case is 100 wide and 60 high in the middle: from x 110 to 210, y 90 to 150.
let columns: [CGFloat] = [2, 40, 70, 90, 100, 106, 108, 109, 110, 111, 114, 120, 135, 160]
let orange = Color(.sRGB, red: 0.9, green: 0.45, blue: 0.1, opacity: 1)
let teal = Color(.sRGB, red: 0.1, green: 0.55, blue: 0.6, opacity: 1)

func log(_ text: String) {
    print("NASHI_LAUNCH: \(text)")
    fflush(nil)
}

@MainActor let picture: UIImage = {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: CGSize(width: 100, height: 60), format: format).image { context in
        UIColor(red: 0.9, green: 0.45, blue: 0.1, alpha: 1).setFill()
        context.fill(CGRect(x: 0, y: 0, width: 50, height: 60))
        UIColor(red: 0.1, green: 0.55, blue: 0.6, alpha: 1).setFill()
        context.fill(CGRect(x: 50, y: 0, width: 50, height: 60))
    }
}()

var block: some View { Rectangle().fill(orange).frame(width: 100, height: 60) }
var word: some View {
    Text("HHHH").font(.system(size: 36, weight: .bold)).foregroundColor(teal).frame(width: 100, height: 60)
}
@MainActor var image: some View { Image(uiImage: picture) }
var pair: some View {
    ZStack {
        Rectangle().fill(orange.opacity(0.6)).frame(width: 100, height: 60)
        Rectangle().fill(teal.opacity(0.6)).frame(width: 60, height: 60)
    }
}

@MainActor var cases: [(String, AnyView)] {
    var list: [(String, AnyView)] = [("plain", AnyView(block))]
    for radius in [3.0, 20.0, 60.0] {
        for opaque in [false, true] {
            let kind = opaque ? "opaque" : "clear"
            list.append(("shape-\(Int(radius))-\(kind)", AnyView(block.blur(radius: radius, opaque: opaque))))
            list.append(("text-\(Int(radius))-\(kind)", AnyView(word.blur(radius: radius, opaque: opaque))))
            list.append(("image-\(Int(radius))-\(kind)", AnyView(image.blur(radius: radius, opaque: opaque))))
        }
    }
    list += [
        ("pair-10", AnyView(pair.blur(radius: 10))),
        ("pair-10-opaque", AnyView(pair.blur(radius: 10, opaque: true))),
        ("blur-inside-clip", AnyView(block.blur(radius: 10).clipped())),
        ("blur-around-clip", AnyView(block.clipShape(Circle()).blur(radius: 10))),
        ("blur-inside-opacity", AnyView(block.blur(radius: 10).opacity(0.5))),
        ("blur-around-opacity", AnyView(pair.opacity(0.5).blur(radius: 10))),
        ("blur-inside-rotation", AnyView(block.blur(radius: 10).rotationEffect(.degrees(30)))),
        ("blur-around-rotation", AnyView(block.rotationEffect(.degrees(30)).blur(radius: 10))),
        ("blur-twice-6-8", AnyView(block.blur(radius: 6).blur(radius: 8))),
        ("blur-offset-inside", AnyView(block.offset(x: 40).blur(radius: 10))),
        ("blur-offset-inside-opaque", AnyView(block.offset(x: 40).blur(radius: 10, opaque: true))),
        ("blur-whole-window", AnyView(teal.frame(width: width, height: height).blur(radius: 20))),
        ("blur-whole-window-opaque", AnyView(teal.frame(width: width, height: height).blur(radius: 20, opaque: true))),
        ("radius-zero", AnyView(block.blur(radius: 0))),
        ("radius-negative-10", AnyView(block.blur(radius: -10))),
        ("radius-negative-10-opaque", AnyView(block.blur(radius: -10, opaque: true))),
        ("radius-nan", AnyView(block.blur(radius: .nan))),
        ("radius-infinity", AnyView(block.blur(radius: .infinity))),
    ]
    return list
}

/// The pixels of a case drawn in a window of its own.
@MainActor
func samples(_ content: AnyView, scene: UIWindowScene) -> String {
    let host = UIHostingController(rootView: content
        .frame(width: width, height: height)
        .ignoresSafeArea())
    let window = UIWindow(windowScene: scene)
    window.frame = CGRect(x: 0, y: 0, width: width, height: height)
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
    return columns.map { column in
        let x = Int(column) * 3 + 1, y = Int(height / 2) * 3 + 1
        guard x < drawn.width, y < drawn.height else { return "outside" }
        let offset = y * context.bytesPerRow + x * 4
        return (0..<4).map { String(bytes[offset + $0]) }.joined(separator: "/")
    }.joined(separator: " ")
}

@MainActor
func record(_ scene: UIWindowScene) {
    for (name, content) in cases {
        log("\(name) \(samples(content, scene: scene))")
    }
    print("NASHI_LAUNCH_ACTIVE")
    fflush(nil)
}

private struct Root: View {
    @State private var presses = 0
    @State private var on = false

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: 70)
            row(Button {
                presses += 1
            } label: {
                Text("Press").frame(width: 100, height: 40).background(orange)
            }.blur(radius: 8))
            row(Toggle("Switch", isOn: $on).frame(width: 160).blur(radius: 4))
            Text("presses \(presses), switch \(on ? "on" : "off")")
            Spacer()
        }
        .ignoresSafeArea()
    }

    private func row(_ content: some View) -> some View {
        content.frame(height: 70)
    }
}

@MainActor
final class BlurAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Root())
        self.window = window
        window.makeKeyAndVisible()
        DispatchQueue.main.async {
            guard let scene = window.windowScene else {
                log("no window scene")
                return
            }
            record(scene)
        }
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(BlurAppDelegate.self))
