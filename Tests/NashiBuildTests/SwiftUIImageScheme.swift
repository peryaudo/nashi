// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit
import CoreGraphics

// An image's dynamic tint follows the content's color scheme in a light window, at its own size and resized.
@main @MainActor struct ImageScheme {
    static func main() {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        let square = UIGraphicsImageRenderer(size: CGSize(width: 60, height: 60), format: format).image { context in
            UIColor.black.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 60, height: 60))
        }
        let tinted = square.withTintColor(UIColor { $0.userInterfaceStyle == .dark ? .blue : .red },
                                          renderingMode: .alwaysOriginal)
        func view(_ scheme: ColorScheme, resized: Bool) -> AnyView {
            let image = Image(uiImage: tinted)
            let shown = resized ? AnyView(image.resizable().frame(width: 90, height: 90)) : AnyView(image)
            return AnyView(shown.frame(width: 200, height: 200).environment(\.colorScheme, scheme))
        }
        for resized in [false, true] {
            let host = UIHostingController(rootView: view(.light, resized: resized))
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
            window.overrideUserInterfaceStyle = .light
            window.rootViewController = host
            window.makeKeyAndVisible()
            // The same view twice over, so that what was kept of one scheme is not shown in the other.
            for scheme in [ColorScheme.light, .dark, .light] {
                host.rootView = view(scheme, resized: resized)
                window.layoutIfNeeded()
                let expected = scheme == .dark ? [0, 0, 255] : [255, 0, 0]
                let color = center(host.view)
                precondition(color == expected, "resized \(resized), \(scheme): \(color)")
            }
            window.isHidden = true
        }
    }

    private static func center(_ view: UIView) -> [Int] {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { _ in
            _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
        }
        let width = Int(view.bounds.width), height = Int(view.bounds.height)
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                    bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(image.cgImage!, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        let start = (height / 2 * width + width / 2) * 4
        return (0..<3).map { Int(bytes[start + $0]) }
    }
}
