// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_copy_attribute_each_key_named_japanese(_ r: Recorder) {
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
    let d = CTFontDescriptorCreateWithNameAndSize("BIZUDGothic-Regular" as CFString, 20)
    let keys: [(String, CFString)] = [("URL", kCTFontURLAttribute), ("Name", kCTFontNameAttribute), ("DisplayName", kCTFontDisplayNameAttribute), ("FamilyName", kCTFontFamilyNameAttribute), ("StyleName", kCTFontStyleNameAttribute), ("Traits", kCTFontTraitsAttribute), ("Variation", kCTFontVariationAttribute), ("Size", kCTFontSizeAttribute), ("Matrix", kCTFontMatrixAttribute), ("CascadeList", kCTFontCascadeListAttribute), ("CharacterSet", kCTFontCharacterSetAttribute), ("Languages", kCTFontLanguagesAttribute), ("BaselineAdjust", kCTFontBaselineAdjustAttribute), ("MacintoshEncodings", kCTFontMacintoshEncodingsAttribute), ("Features", kCTFontFeaturesAttribute), ("FeatureSettings", kCTFontFeatureSettingsAttribute), ("FixedAdvance", kCTFontFixedAdvanceAttribute), ("Orientation", kCTFontOrientationAttribute), ("Format", kCTFontFormatAttribute), ("RegistrationScope", kCTFontRegistrationScopeAttribute), ("Priority", kCTFontPriorityAttribute), ("Enabled", kCTFontEnabledAttribute), ("Downloadable", kCTFontDownloadableAttribute), ("Downloaded", kCTFontDownloadedAttribute)]
    for (label, key) in keys {
        let value = CTFontDescriptorCopyAttribute(d, key)
        r.record(label + ".present", value != nil)
        guard let value else { continue }
        if label == "Languages", let list = value as? NSArray {
            r.record(label, list.compactMap { $0 as? String }.sorted())
        } else if label == "Features" || label == "FeatureSettings", let list = value as? NSArray {
            r.record(label + ".count", list.count)
        } else {
            r.record(label, encodeAttribute(key as String, value as AnyObject))
        }
    }
}
