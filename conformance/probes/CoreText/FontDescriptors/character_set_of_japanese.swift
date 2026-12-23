// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_character_set_of_japanese(_ r: Recorder) {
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
    let set = CTFontCopyCharacterSet(face("BIZUDGothic-Regular", 12)) as NSCharacterSet
    r.record("members", members(set))
    var bmp = 0
    for point in 0...0xFFFF where set.longCharacterIsMember(UInt32(point)) { bmp += 1 }
    r.record("bmpCount", bmp)
    var supplementary = 0
    for point in 0x10000...0x2FFFF where set.longCharacterIsMember(UInt32(point)) { supplementary += 1 }
    r.record("supplementaryCount", supplementary)
    func ranges(_ key: String, _ set: NSCharacterSet) {
        var total = 0
        for block in Array(0..<0x30) + [0xE0] {
            var runs: [String] = []
            var first: Int? = nil
            let base = block * 0x1000
            for point in base...(base + 0x1000) {
                if point < base + 0x1000 && set.longCharacterIsMember(UInt32(point)) {
                    total += 1
                    if first == nil { first = point }
                } else if let start = first {
                    runs.append(String(start, radix: 16) + "-" + String(point - 1, radix: 16))
                    first = nil
                }
            }
            if !runs.isEmpty {
                r.record(key + ".block" + String(block, radix: 16), runs.joined(separator: ","))
            }
        }
        r.record(key + ".total", total)
    }
    ranges("BIZUDGothic-Regular", CTFontCopyCharacterSet(face("BIZUDGothic-Regular", 12)) as NSCharacterSet)
    ranges("BIZUDGothic-Bold", CTFontCopyCharacterSet(face("BIZUDGothic-Bold", 12)) as NSCharacterSet)
}
