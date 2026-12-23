// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_preferred_descriptor_against_font(_ r: Recorder) {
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
    let styles: [(String, UIFont.TextStyle)] = [
        ("extraLargeTitle", .extraLargeTitle), ("extraLargeTitle2", .extraLargeTitle2), ("largeTitle", .largeTitle),
        ("title1", .title1), ("title2", .title2), ("title3", .title3), ("headline", .headline), ("body", .body),
        ("callout", .callout), ("subheadline", .subheadline), ("footnote", .footnote), ("caption1", .caption1),
        ("caption2", .caption2)]

    for (label, style) in styles {
        let descriptor = UIFontDescriptor.preferredFontDescriptor(withTextStyle: style)
        let font = UIFont.preferredFont(forTextStyle: style)
        r.record(label, [descriptor == font.fontDescriptor, UIFont(descriptor: descriptor, size: 0) == font])
    }
    // A style given by the caller; the headline one is asked by preferred_descriptor_nil_traits_unknown.
    for (label, style) in styles where style != .headline {
        let sizes: [(String, [UIFontDescriptor.AttributeName: Any])] = [("Alone", [:]), ("Sized", [.size: 31])]
        for (suffix, sized) in sizes {
            var given = sized
            given[.textStyle] = style
            let descriptor = UIFontDescriptor(fontAttributes: given)
            let font = UIFont(descriptor: descriptor, size: 0)
            r.record(label + "Given" + suffix, [Double(descriptor.pointSize), Double(descriptor.symbolicTraits.rawValue),
                                               Double(font.pointSize)])
            r.record(label + "Given" + suffix + "Equals",
                     font == UIFont.preferredFont(forTextStyle: style).withSize(font.pointSize))
        }
    }
}
