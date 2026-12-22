// SPDX-License-Identifier: Apache-2.0
// Logs at launch what each lookup of a bundle image gives (UIKit/UIImage memo, "Images of the app's bundle").
// The images are the app's own single-color rectangles of 4 by 6 points, one color per file.
import UIKit

@MainActor
enum ImageLog {
    static func line(_ text: String) {
        print("NASHI_LAUNCH: \(text)")
        fflush(nil)
    }

    // The center pixel of the bitmap, drawn into an sRGB context of its own size.
    static func sample(_ image: UIImage) -> String {
        guard let bitmap = image.cgImage else { return "no bitmap" }
        let width = bitmap.width, height = bitmap.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                          bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.draw(bitmap, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return "no context" }
        let start = (height / 2 * width + width / 2) * 4
        return pixels[start..<start + 4].map { String($0) }.joined(separator: ",")
    }

    static func describe(_ image: UIImage?) -> String {
        guard let image else { return "nil" }
        return "size=\(Double(image.size.width))x\(Double(image.size.height)) scale=\(Double(image.scale)) "
            + "mode=\(image.renderingMode.rawValue) sample=\(sample(image))"
    }

    static func lookup(_ label: String, _ find: () -> UIImage?) {
        let first = find()
        let second = find()
        let same = first == nil ? "" : " same=\(first === second)"
        line("\(label): \(describe(first))\(same)")
    }

    static func run() {
        line("screen scale=\(Double(UIScreen.main.scale))")
        for name in ["Full", "Full.png", "OneTwo", "One", "Photo", "Adaptive", "SparseDark", "Lit", "Template",
                     "Original", "Shared", "Shared.png", "Folder/Plain", "Plain", "Space/Inner", "Inner",
                     "Space/Deep/Leaf", "Space/Leaf", "Deep/Leaf", "Leaf", "single", "single.png", "triple", "triple.png",
                     "triple@2x", "double", "pair", "NoSuchImage"] {
            lookup("named \(name)") { UIImage(named: name) }
        }
        let styles: [(String, UIUserInterfaceStyle)] = [("light", .light), ("dark", .dark)]
        for name in ["Full", "Adaptive", "SparseDark", "Lit", "single"] {
            for (label, style) in styles {
                let traits = UITraitCollection(userInterfaceStyle: style)
                lookup("\(label) \(name)") { UIImage(named: name, in: Bundle.main, compatibleWith: traits) }
                line("\(label) \(name) is named: \(UIImage(named: name, in: nil, compatibleWith: traits) === UIImage(named: name))")
            }
        }
        for name in ["Full", "single"] {
            lookup("literal \(name)") { UIImage(imageLiteralResourceName: name) }
            line("literal \(name) is named: \(UIImage(imageLiteralResourceName: name) === UIImage(named: name))")
            line("no traits \(name) is named: \(UIImage(named: name, in: nil, compatibleWith: nil) === UIImage(named: name))")
            line("no configuration \(name) is named: \(UIImage(named: name, in: Bundle.main, with: nil) === UIImage(named: name))")
        }
        print("NASHI_LAUNCH_ACTIVE")
        fflush(nil)
    }
}

@MainActor
final class NamedImagesDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIViewController()
        window.makeKeyAndVisible()
        self.window = window
        ImageLog.run()
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(NamedImagesDelegate.self))
