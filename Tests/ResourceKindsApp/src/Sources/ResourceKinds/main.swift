// SPDX-License-Identifier: Apache-2.0
// Logs at launch where the app's plain files and folder reference lie in the bundle, and what `UIImage(named:)`
// gives for image sets that name no scale and for loose image files (docs/spec/nashi/Resources.md).
// Every file is the app's own.
import UIKit

@MainActor
enum ResourceLog {
    static func line(_ text: String) {
        print("NASHI_LAUNCH: \(text)")
        fflush(nil)
    }

    // The path below the bundle, the file's length and its first six bytes.
    static func describe(_ url: URL?) -> String {
        guard let url else { return "nil" }
        let path = url.pathComponents.dropFirst(Bundle.main.bundleURL.pathComponents.count).joined(separator: "/")
        guard let data = try? Data(contentsOf: url) else { return "\(path) unreadable" }
        let head = data.prefix(6).map { String($0) }.joined(separator: ",")
        return "\(path) length=\(data.count) head=\(head)"
    }

    static func file(_ name: String, _ type: String?, _ directory: String? = nil) {
        let found = Bundle.main.url(forResource: name, withExtension: type, subdirectory: directory)
        line("url \(directory ?? "-") \(name) \(type ?? "-"): \(describe(found))")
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

    static func image(_ label: String, _ image: UIImage?) {
        guard let image else { return line("\(label): nil") }
        line("\(label): size=\(Double(image.size.width))x\(Double(image.size.height)) scale=\(Double(image.scale)) "
             + "mode=\(image.renderingMode.rawValue) sample=\(sample(image))")
    }

    static func run() {
        file("records", "json")
        file("records", "json", "Data/Deep")
        file("records.json", nil)
        file("note", "txt")
        file("table", "csv")
        file("marker", nil)
        file("settings", "plist")
        file("photo", "jpg")
        file("scaled@2x", "jpg")
        file("inner", "json")
        file("inner", "json", "Folder")
        file("leaf", "txt", "Folder/Sub")
        file("picture", "png", "Folder")
        file("Folder", nil)
        file("Greeting", "txt")
        for path in ["records.json", "Data/Deep/records.json", "Folder/inner.json", "inner.json",
                     "en.lproj/Greeting.txt", "ja.lproj/Greeting.txt", "Greeting.txt", "Assets.xcassets"] {
            line("exists \(path): \(FileManager.default.fileExists(atPath: Bundle.main.bundlePath + "/" + path))")
        }
        for name in ["Single", "Single.png", "SingleJpeg", "SingleTemplate", "photo", "photo.jpg", "scaled",
                     "scaled.jpg", "scaled@2x.jpg", "Folder/picture", "Folder/picture.png", "picture", "records.json"] {
            image("named \(name)", UIImage(named: name))
        }
        for (label, style) in [("light", UIUserInterfaceStyle.light), ("dark", .dark)] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            image("\(label) SingleDark", UIImage(named: "SingleDark", in: nil, compatibleWith: traits))
        }
        print("NASHI_LAUNCH_ACTIVE")
        fflush(nil)
    }
}

@MainActor
final class ResourceKindsDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIViewController()
        window.makeKeyAndVisible()
        self.window = window
        ResourceLog.run()
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(ResourceKindsDelegate.self))
