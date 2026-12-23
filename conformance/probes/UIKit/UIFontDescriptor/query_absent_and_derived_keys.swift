// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_query_absent_and_derived_keys(_ r: Recorder) {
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
    func safe(_ text: String) -> String {
        let inputs = ["", "Regular", "Bold", "regular", "bold", "NoSuchFace", "NoSuchFont-Regular", "NoSuch Family",
                      "Readable Name", "Another Label"]
        if text.lowercased().hasPrefix("biz") || inputs.contains(text) { return text }
        return "other"
    }
    func number(_ value: Any) -> Double? {
        if let n = value as? Double { return n }
        if let n = value as? CGFloat { return Double(n) }
        if let n = value as? Int { return Double(n) }
        if let n = value as? UInt32 { return Double(n) }
        if let n = value as? UInt { return Double(n) }
        if let n = value as? NSNumber { return n.doubleValue }
        return nil
    }
    func describe(_ value: Any) -> Any {
        if let text = value as? String { return safe(text) }
        if let n = number(value) { return n }
        if let traits = value as? UIFontDescriptor.SymbolicTraits { return Double(traits.rawValue) }
        if let descriptor = value as? UIFontDescriptor { return attributes(descriptor) }
        if value is CharacterSet { return "characterSet" }
        if let list = value as? [Any] { return list.map { describe($0) } }
        var members: [String: Any] = [:]
        if let d = value as? [UIFontDescriptor.TraitKey: Any] {
            for (key, item) in d { members[key.rawValue] = describe(item) }
        } else if let d = value as? [UIFontDescriptor.FeatureKey: Any] {
            for (key, item) in d { members[key.rawValue] = describe(item) }
        } else if let d = value as? [UIFontDescriptor.AttributeName: Any] {
            for (key, item) in d { members[key.rawValue] = describe(item) }
        } else if let d = value as? [String: Any] {
            for (key, item) in d { members[key] = describe(item) }
        } else {
            return "other"
        }
        return members
    }
    func attributes(_ descriptor: UIFontDescriptor) -> [String: Any] {
        var members: [String: Any] = [:]
        for (key, item) in descriptor.fontAttributes { members[key.rawValue] = describe(item) }
        return members
    }
    func matrix(_ m: CGAffineTransform) -> [Double] {
        return [Double(m.a), Double(m.b), Double(m.c), Double(m.d), Double(m.tx), Double(m.ty)]
    }
    let named = UIFontDescriptor(name: "BIZUDGothic-Bold", size: 18)
    let keys: [(String, UIFontDescriptor.AttributeName)] = [
        ("family", .family), ("face", .face), ("traits", .traits), ("matrix", .matrix), ("name", .name),
        ("size", .size), ("textStyle", .textStyle), ("characterSet", .characterSet), ("visibleName", .visibleName)]
    for (label, key) in keys { r.record(label, named.object(forKey: key).map { describe($0) }) }
    r.record("matrixProperty", matrix(named.matrix))
}
