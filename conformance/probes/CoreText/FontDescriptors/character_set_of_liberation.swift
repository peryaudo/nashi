// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_character_set_of_liberation(_ r: Recorder) {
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
    let set = CTFontCopyCharacterSet(face("LiberationSans", 12)) as NSCharacterSet
    r.record("members", members(set))
    var count = 0
    for point in 0x20...0x24F where set.longCharacterIsMember(UInt32(point)) { count += 1 }
    r.record("latinCount", count)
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
    ranges("LiberationSans", CTFontCopyCharacterSet(face("LiberationSans", 12)) as NSCharacterSet)
    ranges("LiberationSans-Bold", CTFontCopyCharacterSet(face("LiberationSans-Bold", 12)) as NSCharacterSet)
    func edited(_ original: [UInt8], _ renames: [(String, String)], _ removed: Set<Int>) -> (bytes: [UInt8], map: [Int: Int]) {
        var bytes = original
        func u16(_ o: Int) -> Int { Int(bytes[o]) << 8 | Int(bytes[o + 1]) }
        func u32(_ o: Int) -> Int { u16(o) << 16 | u16(o + 2) }
        var records: [String: Int] = [:]
        for index in 0..<u16(4) {
            let record = 12 + index * 16
            records[String(decoding: bytes[record..<record + 4], as: UTF8.self)] = record
        }
        let nameStart = u32(records["name"]! + 8)
        let nameEnd = nameStart + u32(records["name"]! + 12)
        for (old, new) in renames {
            let wide = { (text: String) -> [UInt8] in text.utf8.flatMap { [UInt8(0), $0] } }
            for (from, to) in [(Array(old.utf8), Array(new.utf8)), (wide(old), wide(new))] {
                var at = nameStart
                while at + from.count <= nameEnd {
                    if bytes[at] == from[0] && bytes[at..<at + from.count].elementsEqual(from) {
                        bytes.replaceSubrange(at..<at + from.count, with: to)
                        at += from.count
                    } else {
                        at += 1
                    }
                }
            }
        }
        let cmap = u32(records["cmap"]! + 8)
        var wideTable: Int? = nil
        var basicTable: Int? = nil
        for index in 0..<u16(cmap + 2) {
            let record = cmap + 4 + index * 8
            let table = cmap + u32(record + 4)
            if u16(record) == 3 && u16(record + 2) == 10 && u16(table) == 12 { wideTable = table }
            if u16(record) == 3 && u16(record + 2) == 1 && u16(table) == 4 { basicTable = table }
        }
        var map: [Int: Int] = [:]
        if let table = wideTable {
            for group in 0..<u32(table + 12) {
                let at = table + 16 + group * 12
                let first = u32(at)
                for point in first...u32(at + 4) { map[point] = u32(at + 8) + point - first }
            }
        } else if let table = basicTable {
            let count = u16(table + 6) / 2
            for segment in 0..<count {
                let end = u16(table + 14 + segment * 2)
                let start = u16(table + 16 + count * 2 + segment * 2)
                let delta = u16(table + 16 + count * 4 + segment * 2)
                let rangeAt = table + 16 + count * 6 + segment * 2
                let range = u16(rangeAt)
                if start == 0xFFFF { continue }
                for point in start...end {
                    var glyph = 0
                    if range == 0 {
                        glyph = (point + delta) & 0xFFFF
                    } else {
                        let raw = u16(rangeAt + range + (point - start) * 2)
                        if raw != 0 { glyph = (raw + delta) & 0xFFFF }
                    }
                    if glyph != 0 { map[point] = glyph }
                }
            }
        }
        for point in removed { map[point] = nil }
        var groups: [(Int, Int, Int)] = []
        for point in map.keys.sorted() {
            let glyph = map[point]!
            if let last = groups.last, point == last.1 + 1, glyph == last.2 + point - last.0 {
                groups[groups.count - 1].1 = point
            } else {
                groups.append((point, point, glyph))
            }
        }
        var table: [UInt8] = []
        func put16(_ value: Int) { table.append(UInt8((value >> 8) & 0xFF)); table.append(UInt8(value & 0xFF)) }
        func put32(_ value: Int) { put16((value >> 16) & 0xFFFF); put16(value & 0xFFFF) }
        put16(0); put16(2)
        put16(0); put16(4); put32(20)
        put16(3); put16(10); put32(20)
        put16(12); put16(0); put32(16 + groups.count * 12); put32(0); put32(groups.count)
        for group in groups { put32(group.0); put32(group.1); put32(group.2) }
        while bytes.count % 4 != 0 { bytes.append(0) }
        let offset = bytes.count
        bytes.append(contentsOf: table)
        var checksum: UInt32 = 0
        for at in stride(from: 0, to: table.count, by: 4) {
            var word: UInt32 = 0
            for i in 0..<4 { word = word << 8 | UInt32(at + i < table.count ? table[at + i] : 0) }
            checksum = checksum &+ word
        }
        for (field, value) in [(4, Int(checksum)), (8, offset), (12, table.count)] {
            let at = records["cmap"]! + field
            for i in 0..<4 { bytes[at + i] = UInt8((value >> (24 - i * 8)) & 0xFF) }
        }
        return (bytes, map)
    }
    func variant(_ label: String, _ file: String, _ renames: [(String, String)], _ removed: Set<Int>, _ postScript: String) {
        guard let source = fontURL(file), let data = try? Data(contentsOf: source) else {
            r.record(label + ".sourceRead", false)
            return
        }
        let result = edited([UInt8](data), renames, removed)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_cmap_" + label + ".ttf")
        guard (try? Data(result.bytes).write(to: url)) != nil else {
            r.record(label + ".written", false)
            return
        }
        let added = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        defer {
            #if canImport(Darwin)
            if added { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
            #endif
            try? FileManager.default.removeItem(at: url)
        }
        r.record(label + ".registered", added)
        let font = CTFontCreateWithName(postScript as CFString, 12, nil)
        let isEdited = CTFontCopyPostScriptName(font) as String == postScript
        r.record(label + ".sameFace", isEdited)
        guard isEdited else { return }
        let set = CTFontCopyCharacterSet(font) as NSCharacterSet
        for point in [0x2D, 0x3A, 0x200B, 0x2010, 0x2011, 0x2060, 0xA789, 0xFEFF] {
            let key = label + ".u" + String(point, radix: 16)
            r.record(key + ".mapped", result.map[point] != nil)
            r.record(key + ".member", set.longCharacterIsMember(UInt32(point)))
        }
    }
    variant("kept", "LiberationSans-Regular", [("LiberationSans", "LiberationSanq"), ("Liberation Sans", "Liberation Sanq")], [], "LiberationSanq")
    variant("noZeroWidth", "LiberationSans-Regular", [("LiberationSans", "LiberationSanw"), ("Liberation Sans", "Liberation Sanw")], [0x200B, 0x200C, 0x200D, 0x200E, 0x200F], "LiberationSanw")
    variant("noA789", "LiberationSans-Regular", [("LiberationSans", "LiberationSanx"), ("Liberation Sans", "Liberation Sanx")], [0xA789], "LiberationSanx")
    variant("noA789Colon", "LiberationSans-Regular", [("LiberationSans", "LiberationSanz"), ("Liberation Sans", "Liberation Sanz")], [0xA789, 0x3A], "LiberationSanz")
    variant("noHyphen", "LiberationSans-Regular", [("LiberationSans", "LiberationSanj"), ("Liberation Sans", "Liberation Sanj")], [0x2010], "LiberationSanj")
    variant("noHyphenMinus", "LiberationSans-Regular", [("LiberationSans", "LiberationSank"), ("Liberation Sans", "Liberation Sank")], [0x2D, 0x2010], "LiberationSank")
    variant("noZeroWidthSpace", "LiberationSans-Regular", [("LiberationSans", "LiberationSanm"), ("Liberation Sans", "Liberation Sanm")], [0x200B], "LiberationSanm")
    variant("onlyZeroWidthSpace", "LiberationSans-Regular", [("LiberationSans", "LiberationSanv"), ("Liberation Sans", "Liberation Sanv")], [0x200C, 0x200D, 0x200E, 0x200F], "LiberationSanv")
}
