// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_preferred_descriptor_nil_traits_unknown(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL? {
        let manager = FileManager.default
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf"),
           manager.fileExists(atPath: bundled.path) {
            return bundled
        }
        #if !canImport(Darwin)
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + filename + ".ttf")
            if manager.fileExists(atPath: candidate.path) { return candidate }
            let parent = directory.deletingLastPathComponent()
            if parent.path == directory.path { break }
            directory = parent
        }
        #endif
        return nil
    }
    var registered: [URL] = []
    defer {
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
    }
    for file in ["BIZUDGothic-Regular", "BIZUDGothic-Bold"] {
        guard let url = fontURL(file) else {
            r.record("testFontAvailable", false)
            return
        }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
        guard CTFontCopyPostScriptName(CTFontCreateWithName(file as CFString, 12, nil)) as String == file else {
            r.record("testFontAvailable", false)
            return
        }
    }
    func system(_ descriptor: UIFontDescriptor) -> [String: Any] {
        return ["pointSize": Double(descriptor.pointSize), "symbolicTraits": Double(descriptor.symbolicTraits.rawValue)]
    }
    let style = UIFont.TextStyle.title2
    r.record("nilTraitsEquals", UIFontDescriptor.preferredFontDescriptor(withTextStyle: style, compatibleWith: nil)
        == UIFontDescriptor.preferredFontDescriptor(withTextStyle: style))
    let unknown = UIFontDescriptor.preferredFontDescriptor(withTextStyle: UIFont.TextStyle(rawValue: "NashiUnknownStyle"))
    r.record("unknown", system(unknown))
    r.record("unknownIsBody", unknown == UIFontDescriptor.preferredFontDescriptor(withTextStyle: .body))
    let headline = UIFont.TextStyle.headline
    let forms: [(String, Any)] = [("typed", headline), ("raw", headline.rawValue)]
    let others: [(String, [UIFontDescriptor.AttributeName: Any])] = [
        ("alone", [:]), ("name", [.name: "BIZUDGothic-Regular"]), ("size", [.size: 31]),
        ("nameSize", [.name: "BIZUDGothic-Regular", .size: 31])]
    for (form, value) in forms {
        for (other, attributes) in others {
            var given = attributes
            given[.textStyle] = value
            let routes: [(String, UIFontDescriptor)] = [
                ("made", UIFontDescriptor(fontAttributes: given)),
                ("added", UIFontDescriptor(fontAttributes: attributes).addingAttributes([.textStyle: value]))]
            for (route, descriptor) in routes {
                let label = form + "_" + other + "_" + route
                let font = UIFont(descriptor: descriptor, size: 0)
                r.record(label, [Double(descriptor.pointSize), Double(descriptor.symbolicTraits.rawValue),
                                 Double(font.pointSize)])
                r.record(label + "Equals", [
                    font == UIFont.preferredFont(forTextStyle: headline),
                    font == UIFont(name: "BIZUDGothic-Regular", size: font.pointSize),
                    font == UIFont(name: "BIZUDGothic-Bold", size: font.pointSize)])
            }
        }
    }
}
