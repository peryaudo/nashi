// SPDX-License-Identifier: Apache-2.0
// Logs at launch, for each name of Names.swift, whether UIImage(systemName:) answers an image and,
// where it does, the image's size and the box of its colored pixels at 17, 34 and 100 points,
// regular and medium (ADR-0299: numbers of the app's own pictures, nothing else of the drawing).
// All lengths are whole pixels of the scale of 3.
import UIKit

func log(_ text: String) {
    print("NASHI_LAUNCH: \(text)")
    fflush(nil)
}

func pixels(_ points: CGFloat) -> Int { Int((points * 3).rounded()) }

/// "x,y,w,h" of the pixels with any color, from the image's top left corner, and the sum of their
/// alphas in whole pixels. The canvas is 30 pixels wider on every side than the image.
@MainActor
func extent(_ image: UIImage) -> (box: String, covered: Int) {
    let margin = 30
    let width = pixels(image.size.width) + 2 * margin, height = pixels(image.size.height) + 2 * margin
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 3, y: -3)
        UIGraphicsPushContext(context)
        image.withTintColor(.black, renderingMode: .alwaysOriginal)
            .draw(at: CGPoint(x: CGFloat(margin) / 3, y: CGFloat(margin) / 3))
        UIGraphicsPopContext()
    }
    var left = width, top = height, right = -1, bottom = -1, sum = 0
    for y in 0..<height {
        for x in 0..<width {
            let alpha = Int(bytes[(y * width + x) * 4 + 3])
            if alpha == 0 { continue }
            sum += alpha
            left = min(left, x)
            right = max(right, x)
            top = min(top, y)
            bottom = max(bottom, y)
        }
    }
    guard right >= 0 else { return ("none", 0) }
    return ("\(left - margin),\(top - margin),\(right - left + 1),\(bottom - top + 1)", (sum + 127) / 255)
}

/// One line a name: "box <name> nil", or the size and box at each point size.
@MainActor
func logBoxes() {
    for name in names {
        autoreleasepool {
            guard UIImage(systemName: name) != nil else { return log("box \(name) nil") }
            let fields = [17, 34, 100].map { pointSize -> String in
                autoreleasepool {
                    let configuration = UIImage.SymbolConfiguration(pointSize: CGFloat(pointSize), weight: .regular,
                                                                    scale: .medium)
                    guard let image = UIImage(systemName: name, withConfiguration: configuration) else { return "nil" }
                    return "\(pixels(image.size.width))x\(pixels(image.size.height)):\(extent(image).box)"
                }
            }
            log("box \(name) \(fields.joined(separator: " "))")
        }
    }
}

final class CommonSymbolsDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIViewController()
        window.makeKeyAndVisible()
        self.window = window
        log("screen scale=\(Double(UIScreen.main.scale))")
        logBoxes()
        print("NASHI_LAUNCH_ACTIVE")
        fflush(nil)
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(CommonSymbolsDelegate.self))
