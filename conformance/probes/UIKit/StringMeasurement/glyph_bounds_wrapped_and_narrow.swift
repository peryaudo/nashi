// SPDX-License-Identifier: Apache-2.0
// The oracle's app holds the Liberation Sans files, not registered with the system (ADR-0296).
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_StringMeasurement_glyph_bounds_wrapped_and_narrow(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL {
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf") {
            return bundled
        }
        #if !canImport(Darwin)
        // The target's host runs beneath the checkout and builds staged copies of the sources.
        var directory = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + filename + ".ttf")
            if FileManager.default.fileExists(atPath: candidate.path) { return candidate }
            let parent = directory.deletingLastPathComponent()
            if parent.path == directory.path { break }
            directory = parent
        }
        #endif
        var source = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { source.deleteLastPathComponent() }
        let fromSource = source.appendingPathComponent("fonts/" + filename + ".ttf")
        if FileManager.default.fileExists(atPath: fromSource.path) { return fromSource }
        return URL(fileURLWithPath: "conformance/fonts/" + filename + ".ttf")
    }
    var registered: [URL] = []
    defer {
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
    }
    for file in ["BIZUDGothic-Regular", "BIZUDGothic-Bold", "LiberationSans-Regular"] {
        let url = fontURL(file)
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
    }
    func checkedFont(_ name: String, _ size: CGFloat) -> UIFont? {
        guard let font = UIFont(name: name, size: size), font.fontName == name else {
            r.record("testFontAvailable", false)
            return nil
        }
        return font
    }
    func number(_ value: CGFloat) -> Any {
        if value.isNaN { return "nan" }
        if value.isInfinite { return value > 0 ? "inf" : "-inf" }
        if abs(value) > 1e12 { return value > 0 ? "huge" : "-huge" }
        return Double(value)
    }
    func pair(_ value: CGSize) -> [Any] { [number(value.width), number(value.height)] }
    func quad(_ value: CGRect) -> [Any] {
        [number(value.origin.x), number(value.origin.y), number(value.size.width), number(value.size.height)]
    }
    func attributed(_ string: String, _ font: UIFont) -> NSAttributedString {
        NSAttributedString(string: string, attributes: [.font: font])
    }
    func joined(_ parts: [(String, UIFont)]) -> NSAttributedString {
        let result = NSMutableAttributedString()
        for part in parts { result.append(attributed(part.0, part.1)) }
        return result
    }
    func stringSize(_ string: String, _ font: UIFont) -> [Any] {
        pair((string as NSString).size(withAttributes: [.font: font]))
    }
    func stringBounds(_ string: String, _ font: UIFont, _ width: CGFloat, _ height: CGFloat,
                      _ options: NSStringDrawingOptions) -> [Any] {
        quad((string as NSString).boundingRect(with: CGSize(width: width, height: height), options: options,
                                               attributes: [.font: font], context: nil))
    }
    func bounds(_ string: NSAttributedString, _ width: CGFloat, _ height: CGFloat,
                _ options: NSStringDrawingOptions) -> [Any] {
        quad(string.boundingRect(with: CGSize(width: width, height: height), options: options, context: nil))
    }
    let plain: NSStringDrawingOptions = []
    let fragment: NSStringDrawingOptions = .usesLineFragmentOrigin
    guard let sans = checkedFont("LiberationSans", 16) else { return }
    for width: CGFloat in [20, 1000] {
        let cases: [(String, NSStringDrawingOptions)] = [("baseline", .usesDeviceMetrics),
                                                         ("fragment", [fragment, .usesDeviceMetrics])]
        for (key, combined) in cases {
            r.record("\(key).w\(Int(width))", [stringBounds("Ag Ag", sans, width, 1000, combined),
                                              bounds(attributed("Ag Ag", sans), width, 1000, combined)])
        }
    }
    for height: CGFloat in [18, 36] {
        r.record("dropped.h\(Int(height))", [stringBounds("aaa bbb ccc", sans, 40, height, [fragment, .usesDeviceMetrics]),
                                            bounds(attributed("aaa bbb ccc", sans), 40, height, [fragment, .usesDeviceMetrics])])
    }
    let cut: NSStringDrawingOptions = [fragment, .usesDeviceMetrics, .truncatesLastVisibleLine]
    r.record("cut.h18", [stringBounds("aaa bbb ccc", sans, 40, 18, cut),
                         bounds(attributed("aaa bbb ccc", sans), 40, 18, cut)])
}
