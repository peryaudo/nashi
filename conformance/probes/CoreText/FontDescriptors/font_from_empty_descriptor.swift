// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_font_from_empty_descriptor(_ r: Recorder) {
    let testNames = ["LiberationSans", "LiberationSans-Bold", "BIZUDGothic-Regular", "BIZUDGothic-Bold"]
    let testFamilies = ["Liberation Sans", "BIZ UDGothic"]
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
        #if canImport(Darwin)
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
        #endif
    }
    func registerTestFonts() -> Bool {
        for file in ["LiberationSans-Regular", "LiberationSans-Bold", "BIZUDGothic-Regular", "BIZUDGothic-Bold"] {
            guard let url = fontURL(file) else {
                r.record("testFontAvailable." + file, false)
                return false
            }
            if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
                registered.append(url)
            }
        }
        for name in ["LiberationSans", "LiberationSans-Bold", "BIZUDGothic-Regular", "BIZUDGothic-Bold"] {
            let font = CTFontCreateWithName(name as CFString, 12, nil)
            guard CTFontCopyPostScriptName(font) as String == name else {
                r.record("testFontAvailable." + name, false)
                return false
            }
        }
        return true
    }
    guard registerTestFonts() else { return }
    func face(_ name: String, _ size: CGFloat) -> CTFont {
        return CTFontCreateWithName(name as CFString, size, nil)
    }
    func dict(_ entries: [String: Any]) -> CFDictionary { entries as CFDictionary }
    func members(_ set: NSCharacterSet) -> [String: Bool] {
        let points: [(String, UInt32)] = [
            ("A", 0x41), ("eAcute", 0xE9), ("hiraganaA", 0x3042), ("U2000B", 0x2000B), ("null", 0),
            ("lineFeed", 0x0A), ("space", 0x20), ("softHyphen", 0xAD), ("lineSeparator", 0x2028), ("UFFFF", 0xFFFF),
        ]
        var out: [String: Bool] = [:]
        for (label, point) in points { out[label] = set.longCharacterIsMember(point) }
        return out
    }
    func encodeData(_ data: Data) -> [String: Any] {
        var out: [String: Any] = ["length": data.count]
        if data.count == 48 {
            var numbers: [Double] = []
            data.withUnsafeBytes { raw in
                for i in 0..<6 { numbers.append(raw.loadUnaligned(fromByteOffset: i * 8, as: Double.self)) }
            }
            out["doubles"] = numbers
        }
        return out
    }
    func encode(_ value: AnyObject) -> Any {
        if let text = value as? String { return text }
        if let number = value as? NSNumber { return number.doubleValue }
        if let map = value as? NSDictionary {
            var out: [String: Any] = [:]
            for (key, item) in map { out[(key as? String) ?? "?"] = encode(item as AnyObject) }
            return out
        }
        if let list = value as? NSArray {
            var out: [Any] = []
            for item in list { out.append(encode(item as AnyObject)) }
            return out
        }
        if let url = value as? NSURL { return ["url": url.lastPathComponent ?? ""] }
        if let data = value as? NSData { return ["data": encodeData(data as Data)] }
        if let set = value as? NSCharacterSet { return ["characterSet": members(set)] }
        if CFGetTypeID(value) == CFDataGetTypeID() { return ["data": encodeData((value as! CFData) as Data)] }
        if CFGetTypeID(value) == CTFontDescriptorGetTypeID() {
            let other = value as! CTFontDescriptor
            let name = CTFontDescriptorCopyAttribute(other, kCTFontNameAttribute) as? String
            if let name, testNames.contains(name) { return ["descriptor": name] }
            return ["descriptor": "other"]
        }
        return "unrecognized"
    }
    func encodeAttribute(_ key: String, _ value: AnyObject) -> Any {
        if key == kCTFontCascadeListAttribute as String {
            guard let list = value as? NSArray else { return "present" }
            var names: [String] = []
            for item in list {
                let entry = encode(item as AnyObject) as? [String: String]
                guard let name = entry?["descriptor"], name != "other" else { return "containsOtherFonts" }
                names.append(name)
            }
            return names
        }
        return encode(value)
    }
    func dump(_ key: String, _ descriptor: CTFontDescriptor) {
        let map = CTFontDescriptorCopyAttributes(descriptor) as NSDictionary
        var out: [String: Any] = [:]
        for (name, item) in map {
            let label = (name as? String) ?? "?"
            out[label] = encodeAttribute(label, item as AnyObject)
        }
        r.record(key + ".attributes", out)
    }
    func advance(_ font: CTFont, _ text: String) -> [Double] {
        let units = Array(text.utf16)
        var glyphs = Array(repeating: CGGlyph(0), count: units.count)
        _ = CTFontGetGlyphsForCharacters(font, units, &glyphs, units.count)
        var sizes = Array(repeating: CGSize.zero, count: units.count)
        _ = CTFontGetAdvancesForGlyphs(font, .default, glyphs, &sizes, units.count)
        return sizes.flatMap { [Double($0.width), Double($0.height)] }
    }
    func fontInfo(_ key: String, _ font: CTFont?) {
        guard let font else {
            r.record(key + ".nil", true)
            return
        }
        r.record(key + ".nil", false)
        let name = CTFontCopyPostScriptName(font) as String
        let isTest = testNames.contains(name)
        r.record(key + ".testFont", isTest)
        r.record(key + ".size", Double(CTFontGetSize(font)))
        if isTest {
            r.record(key + ".name", name)
            r.record(key + ".ascent", Double(CTFontGetAscent(font)))
            r.record(key + ".advanceA", advance(font, "A"))
        }
    }
    let d = CTFontDescriptorCreateWithAttributes(dict([:]))
    fontInfo("font", CTFontCreateWithFontDescriptor(d, 0, nil))
    func faceInfo(_ key: String, _ attributes: [String: Any]) {
        let font = CTFontCreateWithFontDescriptor(CTFontDescriptorCreateWithAttributes(dict(attributes)), 22, nil)
        let name = CTFontCopyPostScriptName(font) as String
        r.record(key + ".testFont", testNames.contains(name))
        if testNames.contains(name) { r.record(key + ".name", name) }
        r.record(key + ".size", Double(CTFontGetSize(font)))
        r.record(key + ".symbolicTraits", CTFontGetSymbolicTraits(font).rawValue)
    }
    let bold: [String: Any] = [kCTFontSymbolicTrait as String: NSNumber(value: CTFontSymbolicTraits.traitBold.rawValue)]
    let heavy: [String: Any] = [kCTFontWeightTrait as String: NSNumber(value: 0.4)]
    faceInfo("boldTraitOnly", [kCTFontTraitsAttribute as String: bold])
    faceInfo("weightTraitOnly", [kCTFontTraitsAttribute as String: heavy])
    faceInfo("boldStyleOnly", [kCTFontStyleNameAttribute as String: "Bold"])
    let alone: [(String, CTFontSymbolicTraits)] = [
        ("italicOnly", [.traitItalic]), ("monoSpaceOnly", [.traitMonoSpace]), ("boldMonoSpace", [.traitBold, .traitMonoSpace]),
    ]
    for (label, value) in alone {
        let wanted: [String: Any] = [kCTFontSymbolicTrait as String: NSNumber(value: value.rawValue)]
        faceInfo(label, [kCTFontTraitsAttribute as String: wanted])
    }
}
