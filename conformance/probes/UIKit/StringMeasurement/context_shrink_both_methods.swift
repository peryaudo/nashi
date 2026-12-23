// SPDX-License-Identifier: Apache-2.0
// The oracle's app holds the Liberation Sans files, not registered with the system (ADR-0296).
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_StringMeasurement_context_shrink_both_methods(_ r: Recorder) {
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
    guard let biz = checkedFont("BIZUDGothic-Regular", 20) else { return }
    guard let sans = checkedFont("LiberationSans", 16) else { return }
    let cases: [(String, String, UIFont, CGSize)] = [
        ("square", "cccc dddd", biz, CGSize(width: 60, height: 22)),
        ("proportional", "aaa bbb", sans, CGSize(width: 40, height: 20)),
        ("empty", "", biz, CGSize(width: 40, height: 5)),
    ]
    for (key, string, font, size) in cases {
        for minimum: CGFloat in [0.5, 0.8, 0.9, 0.95, 0.99] {
            let first = NSStringDrawingContext()
            first.minimumScaleFactor = minimum
            let fromString = (string as NSString).boundingRect(with: size, options: fragment,
                                                               attributes: [.font: font], context: first)
            let second = NSStringDrawingContext()
            second.minimumScaleFactor = minimum
            let fromAttributed = attributed(string, font).boundingRect(with: size, options: fragment, context: second)
            r.record("\(key).m\(Double(minimum))",
                     [[quad(fromString), number(first.actualScaleFactor), quad(first.totalBounds)],
                      [quad(fromAttributed), number(second.actualScaleFactor), quad(second.totalBounds)]])
        }
    }
}
