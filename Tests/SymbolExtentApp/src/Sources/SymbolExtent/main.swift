// SPDX-License-Identifier: Apache-2.0
// Logs at launch, for system symbols, the box of the colored pixels inside the image and, for outline
// symbols under each weight, how much of that box is covered (ADR-0299: numbers of the app's own
// pictures, nothing else of the drawing). Also the sizes of the names that have none recorded yet.
// All lengths are whole pixels of the scale of 3.
import SwiftUI
import UIKit

func log(_ text: String) {
    print("NASHI_LAUNCH: \(text)")
    fflush(nil)
}

let weights: [UIImage.SymbolWeight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
let scales: [UIImage.SymbolScale] = [.small, .medium, .large]

func pixels(_ points: CGFloat) -> Int { Int((points * 3).rounded()) }

@MainActor
func symbol(_ name: String, _ pointSize: CGFloat, _ weight: UIImage.SymbolWeight, _ scale: UIImage.SymbolScale) -> UIImage? {
    UIImage(systemName: name, withConfiguration:
        UIImage.SymbolConfiguration(pointSize: pointSize, weight: weight, scale: scale))
}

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

/// One line a name: the image's size and the box at 17, 34 and 100 points, regular and medium.
@MainActor
func logBoxes() {
    for name in names {
        let fields = [17, 34, 100].map { pointSize -> String in
            autoreleasepool {
                guard let image = symbol(name, CGFloat(pointSize), .regular, .medium) else { return "nil" }
                return "\(pixels(image.size.width))x\(pixels(image.size.height)):\(extent(image).box)"
            }
        }
        log("box \(name) \(fields.joined(separator: " "))")
    }
}

/// One line a name at 34 points: the box and the covered pixels under each of the nine weights.
@MainActor
func logWeights() {
    let outlines = ["heart", "star", "circle", "square", "bell", "person", "house", "gearshape", "trash", "folder",
                    "doc", "envelope", "bookmark", "clock", "calendar", "camera", "cart", "cloud", "flag", "lock",
                    "message", "magnifyingglass", "globe", "plus.circle", "checkmark.circle", "info.circle",
                    "sun.max", "moon", "tag", "paperplane", "xmark", "plus", "checkmark", "chevron.right"]
    for name in outlines {
        let fields = weights.map { weight -> String in
            autoreleasepool {
                guard let image = symbol(name, 34, weight, .medium) else { return "nil" }
                let value = extent(image)
                return "\(value.box):\(value.covered)"
            }
        }
        log("weight \(name) \(fields.joined(separator: " "))")
    }
}

/// The values of one name over the closed domain of docs/spec/UIKit/SymbolLookup.md, in the order of
/// Sources/UIKit/SymbolSizeData.swift: width, height, insets top, left, bottom, right and baseline,
/// then the natural size of the resizable SwiftUI image.
@MainActor
func logSizes(_ name: String) {
    let styles: [(Int, UIImage.SymbolWeight)] = [11, 12, 13, 15, 16, 20, 22, 28, 34].flatMap { size in
        [UIImage.SymbolWeight.regular, .semibold, .bold].map { (size, $0) }
    }
    var parts: [[(Int, UIImage.SymbolWeight, UIImage.SymbolScale)]] = []
    for size in [17, 100] { parts.append(weights.flatMap { weight in scales.map { (size, weight, $0) } }) }
    parts.append(styles.flatMap { style in scales.map { (style.0, style.1, $0) } })
    parts.append((8...100).map { ($0, .regular, .medium) })
    let fontWeights: [Font.Weight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    let imageScales: [Image.Scale] = [.small, .medium, .large]
    for (part, entries) in parts.enumerated() {
        var sizes: [String] = [], naturals: [String] = []
        for (pointSize, weight, scale) in entries {
            autoreleasepool {
                guard let image = symbol(name, CGFloat(pointSize), weight, scale) else {
                    sizes.append("nil")
                    return
                }
                let insets = image.alignmentRectInsets
                let values = [image.size.width, image.size.height, insets.top, insets.left, insets.bottom,
                              insets.right, image.baselineOffsetFromBottom ?? .nan]
                sizes.append(values.map { $0.isNaN ? "nan" : String(pixels($0)) }.joined(separator: " "))
                let view = Image(systemName: name)
                    .resizable()
                    .font(.system(size: CGFloat(pointSize), weight: fontWeights[weights.firstIndex(of: weight)!]))
                    .imageScale(imageScales[scales.firstIndex(of: scale)!])
                    .fixedSize()
                let natural = UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: 1000, height: 1000))
                naturals.append("\(pixels(natural.width)) \(pixels(natural.height))")
            }
        }
        log("size \(name) \(part) \(sizes.joined(separator: ","))")
        log("natural \(name) \(part) \(naturals.joined(separator: ","))")
    }
}

final class SymbolExtentDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIViewController()
        window.makeKeyAndVisible()
        self.window = window
        log("screen scale=\(Double(UIScreen.main.scale))")
        logBoxes()
        logWeights()
        // speaker.wave.2.fill is recorded already: it shows that this way gives the same values.
        logSizes("speaker.wave.2.fill")
        logSizes("speaker.wave.3.fill")
        print("NASHI_LAUNCH_ACTIVE")
        fflush(nil)
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(SymbolExtentDelegate.self))
