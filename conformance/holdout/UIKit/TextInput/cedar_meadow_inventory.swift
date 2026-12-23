// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_TextInput_cedar_meadow_inventory(_ r: Recorder) {
    let manager = FileManager.default
    var fontFile = Bundle.main.url(forResource: "LiberationSans-Bold", withExtension: "ttf")
    #if !canImport(Darwin)
    // ProbeHost runs in an empty directory beneath the checkout.
    var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
    for _ in 0..<32 where fontFile == nil {
        let candidate = directory.appendingPathComponent("conformance/fonts/LiberationSans-Bold.ttf")
        if manager.fileExists(atPath: candidate.path) { fontFile = candidate }
        directory = directory.deletingLastPathComponent()
    }
    #endif
    guard let url = fontFile, manager.fileExists(atPath: url.path) else {
        r.record("testFontAvailable", false)
        return
    }
    let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    let field = UITextField(frame: CGRect(x: 4, y: 6, width: 90, height: 50))
    func rgba(_ color: UIColor?, _ style: UIUserInterfaceStyle) -> [Double] {
        guard let color else { return [] }
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard color.resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return [] }
        return [red, green, blue, alpha].map { (Double($0) * 1_000_000).rounded() / 1_000_000 }
    }
    let textColor: UIColor? = field.textColor
    r.record("textColorLight", rgba(textColor, .light))
    r.record("textColorDark", rgba(textColor, .dark))
    let font: UIFont? = field.font
    r.record("fontIsBody", font == UIFont.preferredFont(forTextStyle: .body))
    r.record("fontSize", Double(font?.pointSize ?? -1))
    let alignment: NSTextAlignment = field.textAlignment
    r.record("alignment", alignment.rawValue)
    let border: UITextField.BorderStyle = field.borderStyle
    r.record("borderStyle", border.rawValue)
    let secure: Bool = field.isSecureTextEntry
    r.record("secure", secure)
    guard let testFont = UIFont(name: "LiberationSans-Bold", size: 28) else {
        r.record("testFontAvailable", false)
        return
    }
    let canvasSize = CGSize(width: 200, height: 48)
    let window = UIWindow(frame: CGRect(origin: .zero, size: canvasSize))
    window.isHidden = false
    defer { window.isHidden = true }
    let cases: [(String, CGFloat, UIUserInterfaceStyle)] = [("lightOnGray", 0.6, .light), ("darkOnGray", 0.3, .dark)]
    for (key, white, style) in cases {
        let root = UIView(frame: CGRect(origin: .zero, size: canvasSize))
        root.backgroundColor = UIColor(red: white, green: white, blue: white, alpha: 1)
        let field = UITextField(frame: root.bounds)
        field.overrideUserInterfaceStyle = style
        field.borderStyle = .none
        field.font = testFont
        field.placeholder = "EEE"
        root.addSubview(field)
        window.addSubview(root)
        defer { root.removeFromSuperview() }
        root.layoutIfNeeded()
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        let output = UIGraphicsImageRenderer(size: canvasSize, format: format).image { _ in
            root.drawHierarchy(in: root.bounds, afterScreenUpdates: true)
        }
        let area = field.placeholderRect(forBounds: field.bounds).intersection(field.bounds)
        let width = Int(canvasSize.width), height = Int(canvasSize.height)
        guard !area.isNull, let cg = output.cgImage,
              let c = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = c.data else {
            r.record(key + "_available", false)
            continue
        }
        c.draw(cg, in: CGRect(origin: .zero, size: canvasSize))
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        // The first bitmap row is the top row of the picture.
        var darkest = [UInt8(255), 255, 255], lightest = [UInt8(0), 0, 0]
        for y in stride(from: max(0, Int(area.minY.rounded(.up))), to: Int(area.maxY.rounded(.down)), by: 1) {
            for x in stride(from: max(0, Int(area.minX.rounded(.up))), to: Int(area.maxX.rounded(.down)), by: 1) {
                let pixel = (0..<3).map { bytes[y * c.bytesPerRow + x * 4 + $0] }
                let sum = pixel.reduce(0) { $0 + Int($1) }
                if sum < darkest.reduce(0, { $0 + Int($1) }) { darkest = pixel }
                if sum > lightest.reduce(0, { $0 + Int($1) }) { lightest = pixel }
            }
        }
        withExtendedLifetime(c) {}
        r.record(key + "_darkest", darkest.map { Double($0) / 255 }, as: .sample)
        r.record(key + "_lightest", lightest.map { Double($0) / 255 }, as: .sample)
    }
}
