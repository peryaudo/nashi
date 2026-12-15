// SPDX-License-Identifier: Apache-2.0
// The program Strings: what the probes of Foundation/NSString do not observe of the string
// classes on the Nashi target (docs/spec/Foundation/NSString.md, "Not probed" and "What Nashi
// declares"): the members at inputs the oracle did not record, checked against a plain model
// of each rule or against the standard library, and the agreement of members with one another.
// Without an argument it prints one line for every check that fails and, last, the number of
// checks made, which the test states. With an argument it reaches the call the argument names
// and must not come back.

import Foundation

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: @autoclosure () -> String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what())")
    }
}

/// Whether the target's character data, that of Unicode 16.0 (docs/spec/Foundation/NSString.md,
/// N28), assigns the scalar; the one statement of the cut every check below uses.
func assignedOnTarget(_ scalar: Unicode.Scalar) -> Bool {
    scalar.properties.age.map { $0.major < 16 || ($0.major == 16 && $0.minor == 0) } ?? false
}

func ns(_ units: [UInt16]) -> NSString {
    NSString(characters: units, length: units.count)
}

func ns(_ text: String) -> NSString {
    NSString(string: text)
}

func units(_ string: NSString) -> [UInt16] {
    (0..<string.length).map { string.character(at: $0) }
}

func pair(_ range: NSRange) -> [Int] {
    [range.location, range.length]
}

/// A sequence of numbers that is the same in every run.
struct Numbers {
    var state: UInt64 = 0x9E37_79B9_7F4A_7C15
    mutating func next(_ bound: Int) -> Int {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Int((state >> 33) % UInt64(bound))
    }
}

if CommandLine.arguments.count > 1 {
    let argument = CommandLine.arguments[1]
    let long = ns("a string of more than eleven units")
    switch argument {
    case "substring-range": _ = ns("abc").substring(with: NSRange(location: 2, length: 5))
    case "substring-from": _ = ns("abc").substring(from: 4)
    case "substring-to": _ = long.substring(to: -1)
    case "compare-range": _ = long.compare("a", options: [], range: NSRange(location: 40, length: 1))
    case "find-range": _ = long.range(of: "a", options: [], range: NSRange(location: 2, length: Int.max))
    case "set-range": _ = long.rangeOfCharacter(from: .letters, options: [], range: NSRange(location: 1, length: -1))
    case "replace-range": _ = long.replacingOccurrences(of: "a", with: "b", options: [], range: NSRange(location: 0, length: 99))
    case "replace-characters-range": _ = long.replacingCharacters(in: NSRange(location: 99, length: 0), with: "b")
    case "sequences-range": _ = long.rangeOfComposedCharacterSequences(for: NSRange(location: 0, length: 99))
    case "long-index": _ = long.character(at: long.length)
    case "long-characters":
        var buffer = [UInt16](repeating: 0, count: 64)
        long.getCharacters(&buffer, range: NSRange(location: 30, length: 30))
    case "immutable-append": (long as! NSMutableString).append("x")
    case "immutable-delete": (long as! NSMutableString).deleteCharacters(in: NSRange(location: 0, length: 1))
    case "mutable-insert": NSMutableString(string: "abc").insert("x", at: 4)
    case "mutable-delete": NSMutableString(string: "abc").deleteCharacters(in: NSRange(location: 2, length: 2))
    case "mutable-replace": NSMutableString(string: "abc").replaceCharacters(in: NSRange(location: 4, length: 0), with: "x")
    case "mutable-occurrences": _ = NSMutableString(string: "abc").replaceOccurrences(of: "a", with: "b", options: [], range: NSRange(location: 0, length: 4))
    case "regex-find": _ = long.range(of: "a.s", options: .regularExpression)
    case "regex-replace": _ = long.replacingOccurrences(of: "[a-c]", with: "x", options: .regularExpression, range: NSRange(location: 0, length: 3))
    case "regex-compare": _ = long.compare("a", options: .regularExpression)
    case "regex-mutable": _ = NSMutableString(string: "abc").replaceOccurrences(of: "a.c", with: "x", options: [.regularExpression, .caseInsensitive], range: NSRange(location: 0, length: 3))
    case "encoding-data": _ = long.data(using: 12345)
    case "encoding-init": _ = NSString(data: Data([0x61]), encoding: 2)
    case "encoding-length": _ = long.lengthOfBytes(using: 0)
    case "encoding-maximum": _ = long.maximumLengthOfBytes(using: 3)
    case "encoding-convert": _ = long.canBeConverted(to: 8)
    case "encoding-cstring": _ = long.cString(using: 21)
    case "sequence-index": _ = ns("abc").rangeOfComposedCharacterSequence(at: 3)
    case "sequence-index-long": _ = long.rangeOfComposedCharacterSequence(at: long.length + 1)
    case "sequence-index-negative": _ = long.rangeOfComposedCharacterSequence(at: -1)
    case "sequence-index-mutable": _ = NSMutableString(string: "é").rangeOfComposedCharacterSequence(at: 1)
    default: break
    }
    print("returned from \(argument)")
    exit(0)
}

// The objects of the cluster: content, copies and the hash, at lengths around the bound
// between the two immutable classes and with text that is not one repeated letter. `modelHash` is
// in ThirdParty/swift-corelibs-foundation/Tests/Strings/StringHashModel.swift.
for length in Array(0...20) + [31, 32, 33, 95, 96, 97, 98, 127, 128, 129, 200, 1000] {
    let text = (0..<length).map { UInt16(0x30 + ($0 * 7 + length) % 75) }
    let wide = text.map { $0 == 0x40 ? UInt16(0x3042) : $0 }
    for content in [text, wide] {
        let made = ns(content)
        let mutable = NSMutableString(string: String(decoding: content, as: UTF16.self))
        let copy = made.copy() as! NSString
        let mutableCopy = made.mutableCopy() as! NSMutableString
        check(made.length == length && units(made) == content, "content at \(length)")
        check(units(mutable) == content && units(copy) == content && units(mutableCopy) == content, "copies at \(length)")
        check(made.hash == Int(bitPattern: modelHash(content)), "hash at \(length)")
        check(mutable.hash == made.hash && copy.hash == made.hash && mutableCopy.hash == made.hash, "equal hashes at \(length)")
        check(made.isEqual(mutable) && mutable.isEqual(made) && made.isEqual(to: String(decoding: content, as: UTF16.self)), "equality at \(length)")
        mutableCopy.append("x")
        mutable.insert("y", at: 0)
        check(units(made) == content && units(copy) == content, "a copy changed at \(length)")
        check(units(mutableCopy) == content + [0x78] && units(mutable) == [0x79] + content, "changes at \(length)")
        let frozen = mutable.copy() as! NSString
        mutable.setString("")
        check(units(frozen) == [0x79] + content && mutable.length == 0, "the copy of a mutable string at \(length)")
        var part = [UInt16](repeating: 0xFFFF, count: length + 2)
        made.getCharacters(&part[1], range: NSRange(location: 0, length: length))
        check(part == [0xFFFF] + content + [0xFFFF], "getCharacters at \(length)")
    }
}
check(NSString().length == 0 && NSString().isEqual(to: "") && NSString(string: NSString()).length == 0, "the empty string")
check(units(NSString(string: ns([0xD800, 0x61]))) == [0xD800, 0x61], "init(string:) of an object keeps the units")

// The two immutable classes (A22): text with several units that are not one letter, at every
// length around the three bounds, made in each of the ways that give an immutable string.
func modelShort(_ units: [UInt16]) -> Bool {
    let sixtyFour = Array(" -./0123456789ABCDEFGHIJKLMNOPRSTUVWXY_abcdefghijklmnoprstuvwxyz".utf16)
    let thirtyTwo = Array(" .0134CIMRSTacdefghijklmnoprstux".utf16)
    switch units.count {
    case 1...7: return units.allSatisfy { $0 < 0x80 }
    case 8...9: return units.allSatisfy(sixtyFour.contains)
    case 10...11: return units.allSatisfy(thirtyTwo.contains)
    default: return false
    }
}
var classNumbers = Numbers()
let alphabets: [[UInt16]] = [Array(" .0134CIMRSTacdefghijklmnoprstux".utf16), Array(" -./0123456789ABCDEFGHIJKLMNOPRSTUVWXY_abcdefghijklmnoprstuvwxyz".utf16),
                             Array(0...0x7F), Array(0...0x7F) + [0xE9, 0x3042]]
var shortTexts = 0, longTexts = 0
for length in 0...16 {
    for alphabet in alphabets {
        for _ in 0..<40 {
            var content = (0..<length).map { _ in alphabet[classNumbers.next(alphabet.count)] }
            if length > 0 && classNumbers.next(4) == 0 {
                // One unit of a larger alphabet among those of a smaller one, at any index.
                content[classNumbers.next(length)] = UInt16(classNumbers.next(0x80))
            }
            let expected = !modelShort(content)
            shortTexts += expected ? 0 : 1
            longTexts += expected ? 1 : 0
            let text = String(decoding: content, as: UTF16.self)
            let made: [NSString] = [ns(content), ns(text), NSMutableString(string: text).copy() as! NSString, (ns(content).mutableCopy() as! NSMutableString).copy() as! NSString]
            check(made.allSatisfy { ($0 is NSMutableString) == expected }, "the class of \(content): \(made.map { $0 is NSMutableString })")
            check(made.allSatisfy { units($0) == content && $0.hash == made[0].hash && $0.isEqual(made[0]) }, "the content of \(content)")
        }
    }
}
check(shortTexts > 400 && longTexts > 400, "texts of both classes: \(shortTexts), \(longTexts)")

// init(string:) of a String that begins with U+FEFF (O-S): the mark is dropped once, only at
// the start, only by the class itself, and never from one of Foundation's own objects.
let mark = "\u{FEFF}"
let onlyMark = ns(mark)
check(onlyMark.length == 0 && !(onlyMark is NSMutableString) && onlyMark.isEqual(NSString()) && onlyMark.hash == NSString().hash, "the mark alone: \(units(onlyMark))")
check(NSString() is NSMutableString && ns("") is NSMutableString, "the empty string of the class")
for rest in ["a", "5", "Σ", "abcdefgh", "日本語", mark + "a", String(repeating: "long text ", count: 5)] {
    let made = ns(mark + rest)
    check(units(made) == Array(rest.utf16), "the mark before \(rest): \(units(made))")
    check((made is NSMutableString) == !modelShort(Array(rest.utf16)), "the class of what follows the mark: \(rest)")
    check(units(ns("x" + rest + mark)) == Array(("x" + rest + mark).utf16) && units(ns("a" + mark + rest)) == Array(("a" + mark + rest).utf16), "a mark that is not first stays: \(rest)")
    let content = Array((mark + rest).utf16)
    let mutable = NSMutableString(string: mark + rest)
    check(units(mutable) == content && units(mutable.copy() as! NSString) == content && units(mutable.mutableCopy() as! NSMutableString) == content, "a mutable string keeps the mark: \(rest)")
    check(units(ns(content)) == content && units(NSString(string: ns(content))) == content && units(NSString(string: mutable)) == content && units(ns(content).copy() as! NSString) == content,
          "an object keeps the mark: \(rest)")
    check(units((mark + rest) as NSString) == content, "the bridge keeps the mark: \(rest)")
}
check(ns(mark + "Σ").lowercased == "σ" && ns("Α" + mark + "Σ").lowercased == "α" + mark + "ς" && ns(mark + "5").integerValue == 5, "members after the mark was dropped")
// String(utf16CodeUnits:count:) is the String of init(characters:length:): a leading mark stays,
// and only the first count units are read.
for content: [UInt16] in [[], [0xFEFF], [0xFEFF, 0x61], [0x61, 0xFEFF], [0xD83D, 0xDE00, 0x3A3]] {
    check(Array(String(utf16CodeUnits: content, count: content.count).utf16) == content, "String(utf16CodeUnits:count:) of \(content)")
}
check(String(utf16CodeUnits: [0x61, 0x62, 0x63], count: 2) == "ab", "String(utf16CodeUnits:count:) reads count units")
check(String(ns("héllo")) == "héllo" && ("substring" as Substring).dropFirst(3) as NSString == ns("string"), "String.init and the bridge of Substring")
check(AnyHashable(NSMutableString(string: "key")) == AnyHashable("key") && Set([AnyHashable(ns("k")), AnyHashable("k")]).count == 1, "AnyHashable")

// Encodings: every scalar value through the Unicode encodings, every byte through the three
// byte encodings, and UTF-8 input against the standard library's validation.
let unicode: [UInt] = [NSUTF8StringEncoding, NSUTF16StringEncoding, NSUTF16BigEndianStringEncoding, NSUTF16LittleEndianStringEncoding,
                       NSUTF32StringEncoding, NSUTF32BigEndianStringEncoding, NSUTF32LittleEndianStringEncoding]
var block: [UInt16] = []
var blocks: [[UInt16]] = []
for value in (UInt32(0)...0x10FFFF) where !(0xD800...0xDFFF).contains(value) && (value < 0x10000 || value % 97 == 0) {
    if value < 0x10000 {
        block.append(UInt16(value))
    } else {
        block.append(UInt16(0xD800 + ((value - 0x10000) >> 10)))
        block.append(UInt16(0xDC00 + ((value - 0x10000) & 0x3FF)))
    }
    if block.count >= 4096 {
        blocks.append(block)
        block = []
    }
}
blocks.append(block)
for (number, content) in blocks.enumerated() {
    let text = ns(content)
    let scalars = content.filter { !(0xDC00...0xDFFF).contains($0) }.count
    for encoding in unicode {
        guard let data = text.data(using: encoding) else {
            check(false, "block \(number) has no data in \(encoding)")
            continue
        }
        let mark = encoding == NSUTF16StringEncoding ? 2 : encoding == NSUTF32StringEncoding ? 4 : 0
        // A string that begins with U+FEFF loses it when read back with an encoding that looks for a mark.
        let back = NSString(data: data, encoding: encoding).map(units)
        let expected = (encoding == NSUTF8StringEncoding && content.first == 0xFEFF) ? Array(content.dropFirst()) : content
        check(back == expected, "round trip of block \(number) in \(encoding)")
        check(data.count - mark == text.lengthOfBytes(using: encoding), "length of block \(number) in \(encoding)")
        check(text.canBeConverted(to: encoding) && data.count - mark <= text.maximumLengthOfBytes(using: encoding), "bounds of block \(number) in \(encoding)")
        let size = encoding == NSUTF8StringEncoding ? nil : (mark == 2 || encoding == NSUTF16BigEndianStringEncoding || encoding == NSUTF16LittleEndianStringEncoding) ? content.count * 2 : scalars * 4
        check(size == nil || data.count - mark == size, "size of block \(number) in \(encoding)")
    }
    check(text.data(using: NSUTF8StringEncoding).map { [UInt8]($0) } == Array(String(decoding: content, as: UTF16.self).utf8), "UTF-8 of block \(number)")
    if let lossy = text.data(using: NSASCIIStringEncoding, allowLossyConversion: true) {
        check(lossy.allSatisfy { $0 < 0x80 }, "lossy ASCII of block \(number)")
    } else {
        check(false, "no lossy ASCII of block \(number)")
    }
    for encoding in [NSISOLatin1StringEncoding, NSMacOSRomanStringEncoding] {
        let lossy = text.data(using: encoding, allowLossyConversion: true)
        check(lossy?.count == content.count, "lossy length of block \(number) in \(encoding)")
        let strict = text.data(using: encoding)
        check((strict != nil) == text.canBeConverted(to: encoding) && (strict == nil) == (text.lengthOfBytes(using: encoding) == 0), "strict block \(number) in \(encoding)")
    }
}
// What a lossy conversion writes for U+FEFF is not observed (N26): it is written as every
// other unit the encoding lacks.
check([NSASCIIStringEncoding, NSISOLatin1StringEncoding, NSMacOSRomanStringEncoding].allSatisfy { ns([0x61, 0xFEFF]).data(using: $0, allowLossyConversion: true).map { [UInt8]($0) } == [0x61, 0x3F] },
      "U+FEFF in a lossy conversion")
let bytes = (0...255).map { UInt8($0) }
for encoding in [NSASCIIStringEncoding, NSISOLatin1StringEncoding, NSMacOSRomanStringEncoding] {
    guard let text = NSString(data: Data(bytes), encoding: encoding) else {
        check(false, "the bytes in \(encoding)")
        continue
    }
    check(text.length == 256 && Set(units(text)).count == 256, "256 different units in \(encoding)")
    check(units(text.substring(to: 128) as NSString) == bytes[..<128].map { UInt16($0) }, "ASCII in \(encoding)")
    let back = text.data(using: encoding).map { [UInt8]($0) }
    check(back == (encoding == NSASCIIStringEncoding ? nil : bytes), "bytes back in \(encoding)")
    check(text.smallestEncoding == (encoding == NSMacOSRomanStringEncoding ? 30 : 10) && text.fastestEncoding == 10, "encodings of the bytes in \(encoding)")
}
for first in 0...255 {
    var agree = true
    for second in stride(from: 0, through: 255, by: 3) {
        for sequence in [[UInt8(first), UInt8(second)], [UInt8(first), UInt8(second), 0xBF], [UInt8(first), UInt8(second), 0x80, 0x80]] {
            let valid = String(validating: sequence, as: UTF8.self)
            let made = sequence.withUnsafeBytes { NSString(bytes: $0.baseAddress!, length: sequence.count, encoding: NSUTF8StringEncoding) }
            agree = agree && made.map(units) == valid.map { Array($0.utf16) }
        }
    }
    check(agree, "UTF-8 sequences that begin with \(first)")
}
for (text, encoding, expected) in [("a\u{E9}", NSUTF8StringEncoding, [0x61, 0xC3, 0xA9, 0]), ("a\u{E9}", NSISOLatin1StringEncoding, [0x61, 0xE9, 0]),
                                   ("", NSASCIIStringEncoding, [0]), ("a\u{E9}", NSMacOSRomanStringEncoding, [0x61, 0x8E, 0])] as [(String, UInt, [UInt8])] {
    let pointer = ns(text).cString(using: encoding)
    check(pointer.map { p in (0..<expected.count).map { UInt8(truncatingIfNeeded: p[$0]) } } == expected, "cString of \(text) in \(encoding)")
}
check(ns("a\u{E9}").cString(using: NSASCIIStringEncoding) == nil && ns([0x61, 0xD800]).utf8String == nil, "no C string of what cannot be written")
check(ns("日本語 text").utf8String.map { String(cString: $0) } == "日本語 text", "utf8String")
check(NSString(utf8String: "caf\u{E9} \u{1F600}").map(units) == Array("caf\u{E9} \u{1F600}".utf16), "init(utf8String:)")
check(NSString(cString: [0x61, 0xE9, 0].map { CChar(truncatingIfNeeded: $0 as Int) }, encoding: NSISOLatin1StringEncoding).map(units) == [0x61, 0xE9], "init(cString:encoding:)")
let sticky = NSMutableString(string: "abc")
check(sticky.fastestEncoding == 1, "a mutable ASCII string")
sticky.append("\u{E9}")
sticky.deleteCharacters(in: NSRange(location: 3, length: 1))
check(sticky.fastestEncoding == 10 && sticky.smallestEncoding == 1 && (sticky.copy() as! NSString).fastestEncoding == 1, "a mutable string that held a wide unit")

// Searching without equivalences against a plain search, over strings of a small alphabet.
func plainFind(_ text: [UInt16], _ wanted: [UInt16], _ range: Range<Int>, backwards: Bool, anchored: Bool) -> [Int] {
    guard !wanted.isEmpty, wanted.count <= range.count else {
        return [NSNotFound, 0]
    }
    var starts = Array(range.lowerBound...(range.upperBound - wanted.count))
    if backwards {
        starts.reverse()
    }
    if anchored {
        starts = [starts[0]]
    }
    for start in starts where Array(text[start..<(start + wanted.count)]) == wanted {
        return [start, wanted.count]
    }
    return [NSNotFound, 0]
}

var numbers = Numbers()
let alphabet: [UInt16] = [0x61, 0x62, 0x3042, 0xD83D, 0xDE00]
var findAgrees = true, replaceAgrees = true, splitAgrees = true, prefixAgrees = true
for _ in 0..<3000 {
    let text = (0..<numbers.next(14)).map { _ in alphabet[numbers.next(alphabet.count)] }
    let wanted = (0..<numbers.next(4)).map { _ in alphabet[numbers.next(3)] }
    let lower = numbers.next(text.count + 1)
    let range = lower..<(lower + numbers.next(text.count - lower + 1))
    let object = ns(text), wantedText = String(decoding: wanted, as: UTF16.self)
    let searched = NSRange(location: range.lowerBound, length: range.count)
    for (backwards, anchored) in [(false, false), (true, false), (false, true), (true, true)] {
        var options: NSString.CompareOptions = .literal
        if backwards {
            options.insert(.backwards)
        }
        if anchored {
            options.insert(.anchored)
        }
        let found = pair(object.range(of: wantedText, options: options, range: searched))
        if found != plainFind(text, wanted, range, backwards: backwards, anchored: anchored) {
            findAgrees = false
            print("find \(text) \(wanted) \(range) \(backwards) \(anchored): \(found)")
        }
    }
    // Replacing from the front; the immutable member answers with a Swift string, in which
    // half a surrogate pair is U+FFFD, each search beginning after the match before it.
    var replaced: [UInt16] = Array(text[..<range.lowerBound])
    var pieces: [[UInt16]] = [[]]
    var index = range.lowerBound, count = 0
    while index < range.upperBound {
        if !wanted.isEmpty && index + wanted.count <= range.upperBound && Array(text[index..<(index + wanted.count)]) == wanted {
            replaced += [0x5F, 0x5F]
            index += wanted.count
            count += 1
        } else {
            replaced.append(text[index])
            index += 1
        }
    }
    replaced += text[range.upperBound...]
    let mutable = NSMutableString(string: object)
    let made = mutable.replaceOccurrences(of: wantedText, with: "__", options: .literal, range: searched)
    if made != count || units(mutable) != replaced || object.replacingOccurrences(of: wantedText, with: "__", options: .literal, range: searched) != String(decoding: replaced, as: UTF16.self) {
        replaceAgrees = false
        print("replace \(text) \(wanted) \(range): \(made) \(units(mutable))")
    }
    index = 0
    while index < text.count {
        if !wanted.isEmpty && index + wanted.count <= text.count && Array(text[index..<(index + wanted.count)]) == wanted {
            pieces.append([])
            index += wanted.count
        } else {
            pieces[pieces.count - 1].append(text[index])
            index += 1
        }
    }
    // The pieces are Swift strings, in which half a surrogate pair is U+FFFD.
    let expected = pieces.map { String(decoding: $0, as: UTF16.self) }
    if wanted != [0x3042], object.components(separatedBy: wantedText) != expected {
        splitAgrees = false
        print("split \(text) \(wanted): \(object.components(separatedBy: wantedText))")
    }
    let isPrefix = !wanted.isEmpty && text.starts(with: wanted), isSuffix = !wanted.isEmpty && text.reversed().starts(with: wanted.reversed())
    if object.hasPrefix(wantedText) != isPrefix || object.hasSuffix(wantedText) != isSuffix {
        prefixAgrees = false
    }
}
check(findAgrees, "literal searches")
check(replaceAgrees, "literal replacements")
check(splitAgrees, "components")
check(prefixAgrees, "prefixes and suffixes")

// Comparing: the order is one order, equivalent spellings are the same, and what compares the
// same is found whole.
let spellings: [[String]] = [["\u{E9}", "e\u{301}"], ["\u{212B}", "\u{C5}", "A\u{30A}"], ["\u{1D6}", "\u{FC}\u{304}", "u\u{308}\u{304}"],
                             ["\u{1E69}", "s\u{323}\u{307}", "s\u{307}\u{323}", "\u{1E63}\u{307}"], ["\u{AC01}", "\u{1100}\u{1161}\u{11A8}", "\u{AC00}\u{11A8}"],
                             ["\u{1F85}", "\u{3B1}\u{314}\u{301}\u{345}"]]
for group in spellings {
    for a in group {
        for b in group {
            check(ns(a).compare(b) == .orderedSame, "\(Array(a.utf16)) and \(Array(b.utf16)) are one text")
            check(a == b || ns(a).compare(b, options: .literal) != .orderedSame, "\(Array(a.utf16)) and \(Array(b.utf16)) differ literally")
            check(pair(ns("x" + a + "y").range(of: b)) == [1, a.utf16.count], "\(Array(b.utf16)) found as \(Array(a.utf16))")
            check(a == b || ns("x" + a + "y").range(of: b, options: .literal).location == NSNotFound || a.utf16.starts(with: b.utf16), "\(Array(b.utf16)) not found literally in \(Array(a.utf16))")
            check(ns("x" + a).compare("x" + b + "z") == .orderedAscending && ns(a + "z").compare(b) == .orderedDescending, "a longer text is after")
        }
    }
}
for value in UInt16(0xFF01)...0xFF5E {
    let wide = ns([0x78, value]), narrow = String(decoding: [0x78, value - 0xFEE0], as: UTF16.self)
    check(wide.compare(narrow, options: .widthInsensitive) == .orderedSame && wide.compare(narrow) != .orderedSame, "the wide form \(value)")
}
check(ns("\u{FF76}\u{FF76}").compare("\u{30AB}\u{30AB}", options: .widthInsensitive) == .orderedSame && ns("\u{FFE6}").compare("\u{20A9}", options: .widthInsensitive) == .orderedSame, "halfwidth forms")
for (a, b) in [("ǅ", "ǆ"), ("Ǆ", "ǆ"), ("ΟΔΟΣ", "οδος"), ("ΟΔΟΣ", "οδοσ"), ("ﬁ", "FI"), ("ŉ", "ʼN"), ("İ", "i\u{307}"), ("\u{1F0}", "J\u{30C}")] {
    check(ns(a).caseInsensitiveCompare(b) == .orderedSame && ns(b).caseInsensitiveCompare(a) == .orderedSame, "\(a) and \(b) without case")
    check(ns(a).compare(b) != .orderedSame, "\(a) and \(b) with case")
    check(pair(ns("-" + a + "-").range(of: b, options: .caseInsensitive)) == [1, a.utf16.count], "\(b) found as \(a) without case")
}
for (a, b) in [("résumé", "resume"), ("Ångström", "Angstrom"), ("ǖ", "u"), ("a\u{301}\u{302}b", "ab"), ("\u{1E69}", "s")] {
    check(ns(a).compare(b, options: .diacriticInsensitive) == .orderedSame && ns(b).compare(a, options: .diacriticInsensitive) == .orderedSame, "\(a) without marks")
    check(ns(a).compare(b) == .orderedDescending && ns(b).compare(a) == .orderedAscending, "\(a) with marks")
    check(pair(ns(a).range(of: b, options: .diacriticInsensitive)) == [0, a.utf16.count], "\(b) found as \(a) without marks")
}
for (a, b, order) in [("a9", "a10", -1), ("a10", "a9z", 1), ("x007y", "x7y", 0), ("x007y", "x7z", -1), ("1", "a", -1), ("a2b10", "a2b9", 1), ("0", "", 1), ("a01", "a1b", -1)] {
    check(ns(a).compare(b, options: .numeric).rawValue == order && ns(b).compare(a, options: .numeric).rawValue == -order, "\(a) and \(b) by number")
}
let corpus = ["", "a", "A", "b", "B", "ab", "aB", "Ab", "a1", "a01", "a10", "a2", "é", "e\u{301}", "E", "e", "f", "ｅ", "ﬁ", "fi", "ss", "ß", "z", "Z", "_", "日本", "\u{1F600}", "\u{E000}", "か", "が", "か\u{3099}"]
let optionSets: [NSString.CompareOptions] = [[], .literal, .caseInsensitive, .numeric, .diacriticInsensitive, .widthInsensitive, [.caseInsensitive, .diacriticInsensitive, .widthInsensitive],
                                             [.caseInsensitive, .forcedOrdering], [.numeric, .forcedOrdering], [.caseInsensitive, .numeric], [.literal, .caseInsensitive]]
for options in optionSets {
    var antisymmetric = true, transitive = true, found = true
    for a in corpus {
        for b in corpus {
            let order = ns(a).compare(b, options: options).rawValue
            antisymmetric = antisymmetric && order == -ns(b).compare(a, options: options).rawValue && (!a.utf16.elementsEqual(b.utf16) || order == 0)
            if order == 0 && !options.contains(.numeric) && !options.contains(.diacriticInsensitive) && !b.isEmpty {
                var anchored = options
                anchored.insert(.anchored)
                anchored.remove(.forcedOrdering)
                found = found && pair(ns(a).range(of: b, options: anchored)) == [0, a.utf16.count]
            }
            // Marks that one side has and the other lacks are passed over, which is no order.
            for c in corpus where order <= 0 && !options.contains(.diacriticInsensitive) {
                let next = ns(b).compare(c, options: options).rawValue
                if next <= 0 && (order < 0 || next < 0) {
                    transitive = transitive && ns(a).compare(c, options: options).rawValue < 0
                } else if next == 0 && order == 0 {
                    transitive = transitive && ns(a).compare(c, options: options).rawValue == 0
                }
            }
        }
    }
    check(antisymmetric, "the order with \(options.rawValue) has two directions")
    check(transitive, "the order with \(options.rawValue) is one order")
    check(found, "what is the same with \(options.rawValue) is found whole")
}

// Case: every scalar value against the standard library, and the rules of words. A character
// later than the target's Unicode version keeps its case, and no case member gives a character
// later than that version other than the one it was given.
var upper = true, lower = true, withinTarget = true
for value in (UInt32(0)...0x1FFFF) {
    guard let scalar = Unicode.Scalar(value) else {
        continue
    }
    let text = "x" + String(scalar)
    let assigned = assignedOnTarget(scalar)
    for result in [ns(text).uppercased, ns(text).lowercased, ns(text).capitalized, ns(String(scalar)).capitalized] where !result.unicodeScalars.allSatisfy({ assignedOnTarget($0) || $0 == scalar }) {
        withinTarget = false
        print("case result of \(value) beyond the target's version: \(result.unicodeScalars.map { $0.value })")
    }
    // The standard library's mapping, unless it reaches beyond the target's version.
    let mapsUpper = assigned && scalar.properties.uppercaseMapping.unicodeScalars.allSatisfy(assignedOnTarget)
    let mapsLower = assigned && scalar.properties.lowercaseMapping.unicodeScalars.allSatisfy(assignedOnTarget)
    if ns(text).uppercased != (mapsUpper ? text.uppercased() : "X" + String(scalar)) {
        upper = false
        print("uppercased \(value)")
    }
    if ns(text).lowercased != "x" + (mapsLower ? scalar.properties.lowercaseMapping : String(scalar)) && value != 0x3A3 {
        lower = false
        print("lowercased \(value)")
    }
}
check(upper, "uppercased")
check(lower, "lowercased")
check(withinTarget, "case results within the target's version")
check(ns("\u{A7D3}\u{A7D5}").uppercased == "\u{A7D3}\u{A7D5}" && ns("\u{A7D3} \u{A7D5}").capitalized == "\u{A7D3} \u{A7D5}", "a mapping to a character of Unicode 17.0 is not made")
check(ns("\u{A7CE}").lowercased == "\u{A7CE}" && ns("\u{A7CF}").uppercased == "\u{A7CF}", "a character of Unicode 17.0 keeps its case")
check(ns("\u{A7CE}").rangeOfCharacter(from: .letters).location == NSNotFound, "a character of Unicode 17.0 is no letter")
check(ns("\u{A7CB}").lowercased == "\u{264}", "a character of Unicode 16.0 is mapped")
for (text, expected) in [("ΟΔΟΣ ΟΔΟΣ.", "οδος οδος."), ("Σ", "σ"), ("ΑΣ\u{301}", "ας\u{301}"), ("ΑΣ\u{301}Α", "ασ\u{301}α"), ("Α'Σ", "α'ς"), ("1Σ", "1σ"), ("ΑΣ1", "ας1"), ("A\u{1F600}Σ", "a\u{1F600}σ")] {
    check(ns(text).lowercased == expected, "lowercased \(text): \(ns(text).lowercased)")
}
for (text, expected) in [("hello wORLD", "Hello World"), ("o'neil mcDONALD", "O'neil Mcdonald"), ("ǆemal ǄEMAL", "ǅemal ǅemal"), ("a-b_c.d", "A-B_C.D"), ("3rd x2y", "3Rd X2Y"),
                         ("ﬁsh ßa", "Fish Ssa"), ("ΟΔΟΣ ΣΟΣ", "Οδος Σος"), ("e\u{301}cole a\u{300}b", "E\u{301}cole A\u{300}b"), ("日本go", "日本Go"), ("\u{10428}\u{10428}", "\u{10400}\u{10428}")] {
    check(ns(text).capitalized == expected, "capitalized \(text): \(ns(text).capitalized)")
}
// Characters that are passed over (A11, A29): several in a row, at the start, beyond the basic
// plane, and a character outside the ranges the tables hold.
for (text, expected) in [("'Σ", "'ς"), ("\u{301}'\u{AD}Σ", "\u{301}'\u{AD}ς"), ("Σ'", "σ'"), ("Α'\u{301}Σ\u{301}'", "α'\u{301}ς\u{301}'"), ("Α'Σ'Α", "α'σ'α"), ("ΑΣ'1Α", "ας'1α"),
                         ("Α\u{E0101}Σ", "α\u{E0101}ς"), ("Α\u{1171E}Σ", "α\u{1171E}σ"), ("Α\u{20000}Σ", "α\u{20000}σ"), ("Α\u{897}Σ", "α\u{897}ς")] {
    check(ns(text).lowercased == expected, "lowercased \(text): \(ns(text).lowercased)")
}
check(ns("ΑΣ\u{10D50}").lowercased.hasPrefix("ασ") && ns("ΑΣ\u{1C89}").lowercased.hasPrefix("ασ"), "a cased letter after the sigma")
for (text, expected) in [("a'\u{301}\u{AD}b", "A'\u{301}\u{AD}b"), ("'ab 'ab", "'Ab 'Ab"), ("a\u{E0101}b a\u{1171E}b", "A\u{E0101}b A\u{1171E}B"), ("a\u{20000}b", "A\u{20000}B"),
                         ("a\u{897}b a\u{2019}b a\u{2018}b", "A\u{897}b A\u{2019}b A\u{2018}B"), ("\u{1C89}b ^b", "\u{1C89}b ^B")] {
    check(ns(text).capitalized == expected, "capitalized \(text): \(ns(text).capitalized)")
}

// Numeric values at the ends of the integer types and against the standard library's parser.
for (text, expected) in [("9223372036854775807", Int64.max), ("9223372036854775808", Int64.max), ("-9223372036854775808", Int64.min), ("-9223372036854775809", Int64.min),
                         ("99999999999999999999999999", Int64.max), ("-99999999999999999999999999", Int64.min), ("18446744073709551617", Int64.max), ("  +00042abc", 42),
                         ("\u{A0}\t -\u{3000}17", -17), ("١٢٣", 123), ("१२३", 123), ("1\u{FF12}3", 123), ("12.9", 12), ("", 0), ("+", 0), ("x1", 0)] as [(String, Int64)] {
    check(ns(text).longLongValue == expected && ns(text).integerValue == Int(expected), "integer of \(text): \(ns(text).longLongValue)")
    check(ns(text).intValue == Int32(clamping: expected), "intValue of \(text): \(ns(text).intValue)")
}
for text in ["0", "1", "-1", "3.14159", "1e10", "1E-10", "2.5e+3", "123456789012345678901234567890", "0.1", "4.9e-324", "1.7976931348623157e308", "2e308", "-2e308", "0.000001", "9007199254740993", "5e-325"] {
    let expected = Double(text)!
    check(ns(text).doubleValue == expected && ns("  " + text + "x").doubleValue == expected, "doubleValue of \(text): \(ns(text).doubleValue)")
    check(ns(text).floatValue == Float(expected), "floatValue of \(text): \(ns(text).floatValue)")
}
for (text, expected) in [(".5", 0.5), ("5.", 5), ("-.5e1", -5), ("1e", 1), ("1e+", 1), ("1.e2", 100), ("1.2.3", 1.2), ("1e2e3", 100), ("١٫٥", 1), ("\u{FF11}.\u{FF15}", 1.5), ("e5", 0), ("-", 0), ("+.e1", 0)] as [(String, Double)] {
    check(ns(text).doubleValue == expected, "doubleValue of \(text): \(ns(text).doubleValue)")
}
check(ns("-0").doubleValue.sign == .minus && ns("-0").integerValue == 0, "negative zero")
for (text, expected) in [("YES", true), ("true", true), (" \tTrue", true), ("no", false), ("0", false), ("-0009", true), ("+0", false), ("000", false), ("７", false), ("x", false), ("", false), ("y", true), ("t", true), ("1e0", true)] {
    check(ns(text).boolValue == expected, "boolValue of \(text)")
}

// What the numeric members skip, over every code unit made into a string as it is (A12): the
// units of the whitespace set and no other, U+FEFF among the others, and the same after a sign
// for the integer members only.
var skipped = true
for value in UInt16.min...UInt16.max {
    let scalar = Unicode.Scalar(value)
    let category = scalar?.properties.generalCategory
    let space = category == .spaceSeparator || value == 9 || value == 0x200B
    let digit = category == .decimalNumber ? Int(scalar!.properties.numericValue!) : nil
    let sign = value == 0x2B ? 1 : value == 0x2D ? -1 : nil
    let first = space ? 5 : digit.map { $0 * 10 + 5 } ?? sign.map { $0 * 5 } ?? 0
    let afterSign = space ? -5 : digit.map { -($0 * 10 + 5) } ?? 0
    let fraction = value == 0x2E ? 0.5 : nil
    let truth = space || (0x31...0x39).contains(value) || [0x59, 0x79, 0x54, 0x74].contains(value)
    let text = ns([value, 0x35])
    let signed = ns([0x2D, value, 0x35])
    let integers = text.integerValue == first && text.longLongValue == Int64(first) && text.intValue == Int32(first) && signed.integerValue == afterSign
    let doubles = text.doubleValue == fraction ?? Double(first) && signed.doubleValue == (digit.map { -Double($0 * 10 + 5) } ?? fraction.map { -$0 } ?? 0)
    if !integers || !doubles || ns([value, 0x79]).boolValue != truth {
        skipped = false
        print("skipped unit \(value): \(text.integerValue) \(signed.integerValue) \(text.doubleValue) \(signed.doubleValue) \(ns([value, 0x79]).boolValue)")
    }
}
check(skipped, "what the numeric members skip")
check(ns([0xFEFF, 0x35]).integerValue == 0 && ns([0xFEFF, 0x35]).doubleValue == 0 && !ns([0xFEFF, 0x79]).boolValue && ns([0x20, 0xFEFF, 0x35]).integerValue == 0, "the mark is not skipped")
for scalar in ["\u{1D7CF}", "\u{1D7D0}", "\u{E0020}", "\u{1F600}"] {
    check(ns(Array((scalar + "5").utf16)).integerValue == 0 && !ns(Array((scalar + "y").utf16)).boolValue, "nothing beyond the basic plane is skipped or counted: \(scalar.unicodeScalars.first!.value)")
}

// Paths: the members agree with one another over paths made of a few pieces.
let pieces = ["", "/", "a", "b.txt", ".", "..", ".hidden", "c.tar.gz", "~", "d e.f", "g.", "//"]
var paths: Set<String> = []
for a in pieces {
    for b in pieces {
        for c in pieces {
            paths.insert(a + b + c)
            paths.insert(a + "/" + b + "/" + c)
        }
    }
}
var pathsAgree = true
func expect(_ holds: Bool, _ path: String, _ what: String) {
    if !holds {
        pathsAgree = false
        print("path \(path.debugDescription): \(what)")
    }
}
for path in paths.sorted() {
    let object = ns(path)
    let components = object.pathComponents
    let names = path.split(separator: "/").map(String.init)
    expect(components.filter { $0 != "/" } == names, path, "components \(components)")
    expect(components.first == "/" || !path.hasPrefix("/"), path, "the root")
    expect((components.count > 1 && components.last == "/") == (path.count > 1 && path.hasSuffix("/")), path, "the trailing separator")
    expect(object.isAbsolutePath == (path.hasPrefix("/") || path.hasPrefix("~")), path, "isAbsolutePath")
    let last = object.lastPathComponent
    expect(last == (names.last ?? (path.isEmpty ? "" : "/")), path, "lastPathComponent \(last)")
    let parent = object.deletingLastPathComponent
    // What stands before the last name, without the separators that end it; separators that
    // are doubled further up stay as they are written.
    var before = Array(path)
    while before.last == "/" {
        before.removeLast()
    }
    while let end = before.last, end != "/" {
        before.removeLast()
    }
    while before.last == "/" {
        before.removeLast()
    }
    let expectedParent = before.isEmpty && path.hasPrefix("/") ? "/" : String(before)
    expect(parent == expectedParent, path, "deletingLastPathComponent \(parent)")
    let joined = NSString.path(withComponents: components)
    let standard = (path.hasPrefix("/") ? "/" : "") + names.joined(separator: "/")
    expect(joined == standard, path, "path(withComponents:) \(joined)")
    expect(object.appendingPathComponent("") == standard && object.appendingPathComponent("x/") == (standard.isEmpty || standard == "/" ? standard + "x" : standard + "/x"), path, "appendingPathComponent")
    let ext = object.pathExtension
    expect(ext == ns(last).pathExtension && !ext.contains("/") && !ext.contains(" ") && !ext.contains("."), path, "pathExtension \(ext)")
    let bare = object.deletingPathExtension
    let trimmed = names.isEmpty ? standard : String(path[...path.lastIndex(where: { $0 != "/" })!])
    expect(ext.isEmpty ? bare == trimmed : bare + "." + ext == trimmed, path, "deletingPathExtension \(bare)")
    let added = object.appendingPathExtension("png")
    expect(added == (names.isEmpty ? nil : trimmed + ".png"), path, "appendingPathExtension \(added ?? "nil")")
    expect(object.appendingPathExtension("") == (names.isEmpty ? nil : path), path, "appendingPathExtension of nothing")
}
check(pathsAgree, "\(paths.count) paths")
check(ns("a").appendingPathExtension("b c") == nil && ns("a").appendingPathExtension("b/c") == nil && ns("a").appendingPathExtension("b\u{202E}c") == nil, "extensions that are refused")
check(ns("a.b\u{200F}c").pathExtension == "" && ns("a.b\u{200B}c").pathExtension == "b\u{200B}c", "extensions with characters of direction")

// Composed character sequences: every index of a sequence answers with the same range, the
// ranges tile the text, and a range of text grows to whole sequences.
let sequences: [([UInt16], [Int])] = [
    (Array("ab".utf16), [1, 1]), (Array("e\u{301}\u{302}x".utf16), [3, 1]), ([0x301, 0x61], [1, 1]), (Array("\u{1F1EF}\u{1F1F5}\u{1F1FA}\u{1F1F8}\u{1F1EB}".utf16), [4, 4, 2]),
    (Array("\u{1F44D}\u{1F3FD}!".utf16), [4, 1]), (Array("\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}\u{200D}\u{1F466}a".utf16), [11, 1]), (Array("\u{1100}\u{1161}\u{11A8}\u{1100}".utf16), [3, 1]),
    (Array("\u{AC00}\u{11A8}\u{AC01}\u{11A8}\u{1161}".utf16), [2, 2, 1]), (Array("\r\n\n".utf16), [1, 1, 1]), (Array("\u{915}\u{94D}\u{937}\u{93F}a".utf16), [4, 1]),
    ([0xD83D, 0x61, 0xDE00], [1, 1, 1]), (Array("a\u{20DD}\u{FE0F}b".utf16), [3, 1]), (Array("\u{2764}\u{FE0F}\u{200D}\u{1F525}x".utf16), [5, 1]), (Array("\u{1D15E}\u{1D165}".utf16), [4]),
    (Array("\u{30AB}\u{FF9E}\u{30AB}\u{3099}".utf16), [2, 2]), (Array("a\u{200D}".utf16), [2]), (Array("\u{E01}\u{E33}\u{E01}\u{E34}".utf16), [1, 1, 2])]
for (content, lengths) in sequences {
    let text = ns(content)
    var start = 0
    var whole = lengths.reduce(0, +) == content.count
    for length in lengths {
        for index in start..<(start + length) {
            whole = whole && pair(text.rangeOfComposedCharacterSequence(at: index)) == [start, length]
            whole = whole && pair(text.rangeOfComposedCharacterSequences(for: NSRange(location: index, length: 0))) == [start, length]
            whole = whole && pair(text.rangeOfComposedCharacterSequences(for: NSRange(location: index, length: start + length - index))) == [start, length]
            whole = whole && pair(text.rangeOfComposedCharacterSequences(for: NSRange(location: index, length: content.count - index))) == [start, content.count - start]
        }
        start += length
    }
    check(whole, "the sequences of \(content): \((0..<content.count).map { pair(text.rangeOfComposedCharacterSequence(at: $0)) })")
    check(pair(text.rangeOfComposedCharacterSequences(for: NSRange(location: content.count, length: 0))) == [content.count, 0], "the empty range at the end of \(content)")
}

// Character set membership, searching, splitting and trimming.
// The domain_letters and domain_alphanumerics goldens agree on these members
// within this window (docs/spec/Foundation/CharacterSet.md Q1).
let tangutWindow: ClosedRange<UInt32> = 0x16FF1...0x1AFF0
func isTangutWindowMember(_ value: UInt32) -> Bool {
    value == 0x16FF1 || (0x18800...0x18CD5).contains(value) || value == 0x18CFF || value == 0x1AFF0
}

var members = true
for value in UInt32(0)...0x2FFFF {
    guard let scalar = Unicode.Scalar(value) else {
        continue
    }
    // Made of its code units: init(string:) would drop U+FEFF from the start of a String.
    let text = ns(Array(String(scalar).utf16))
    // A character later than the target's Unicode version is unassigned there.
    let assigned = assignedOnTarget(scalar)
    let category = assigned ? scalar.properties.generalCategory : .unassigned
    let space = category == .spaceSeparator || value == 9 || value == 0x200B
    let line = (0xA...0xD).contains(value) || value == 0x85 || value == 0x2028 || value == 0x2029
    // The Todhri letters of 16.0, U+105C0 to U+105F3, are in no set on the target (A38, O-Y).
    let categoryIsLetter = [.uppercaseLetter, .lowercaseLetter, .titlecaseLetter, .modifierLetter, .otherLetter, .nonspacingMark, .spacingMark, .enclosingMark].contains(category)
        && !(0x105C0...0x105F3).contains(value)
    let letter = tangutWindow.contains(value) ? isTangutWindowMember(value) : categoryIsLetter
    for (set, expected) in [(CharacterSet.whitespaces, space), (.whitespacesAndNewlines, space || line), (.decimalDigits, category == .decimalNumber), (.letters, letter),
                            (CharacterSet(charactersIn: "-"), value == 0x2D), (CharacterSet(charactersIn: String(scalar)), true), (CharacterSet(), false)] {
        let found = text.rangeOfCharacter(from: set, options: .backwards)
        if set.contains(scalar) != expected || pair(found) != (expected ? [0, text.length] : [NSNotFound, 0]) {
            members = false
            print("set member \(value): \(pair(found))")
        }
    }
}
check(members, "the members of the sets")
let zeroWidthSpace = "a\u{200B}b"
check(zeroWidthSpace.components(separatedBy: .whitespaces) == ["a", "b"],
      "Swift components split on zero-width whitespace")
let whitespaceStart = zeroWidthSpace.index(after: zeroWidthSpace.startIndex)
check(zeroWidthSpace.rangeOfCharacter(from: .whitespaces) == whitespaceStart..<zeroWidthSpace.index(after: whitespaceStart),
      "Swift character search finds zero-width whitespace")
let alphanumerics = CharacterSet.alphanumerics
check(tangutWindow.allSatisfy { value in
    alphanumerics.contains(Unicode.Scalar(value)!) == isTangutWindowMember(value)
}, "oracle alphanumeric membership across the Tangut blocks")
let spaced = ns(" \t a b\u{3000}\u{1F600} c \n")
check(spaced.trimmingCharacters(in: .whitespaces) == "a b\u{3000}\u{1F600} c \n" && spaced.trimmingCharacters(in: .whitespacesAndNewlines) == "a b\u{3000}\u{1F600} c", "trimming")
check(spaced.trimmingCharacters(in: CharacterSet()) == spaced as String && ns("  ").trimmingCharacters(in: .whitespaces) == "" && ns("").trimmingCharacters(in: .letters) == "", "trimming nothing and everything")
// Short mixed sets project supplementary scalars onto the BMP (CharacterSet.md Q3).
let mixedSeparators = CharacterSet(charactersIn: " \u{1F600}")
check(spaced.components(separatedBy: mixedSeparators) == ["", "\t", "a", "b\u{3000}\u{1F600}", "c", "\n"]
      && ns("a\u{1F600}\u{F600}b").components(separatedBy: mixedSeparators) == ["a\u{1F600}", "b"],
      "components by a set with a projected supplementary separator")
let mixedSearch = CharacterSet(charactersIn: "\u{1F600}c")
check(pair(spaced.rangeOfCharacter(from: mixedSearch, options: [], range: NSRange(location: 4, length: 5))) == [NSNotFound, 0]
      && pair(spaced.rangeOfCharacter(from: mixedSearch, options: [], range: NSRange(location: 4, length: 7))) == [10, 1],
      "bounded search by a set with a projected supplementary member")
check(pair(spaced.rangeOfCharacter(from: .letters, options: [.anchored, .backwards], range: NSRange(location: 0, length: 4))) == [3, 1], "a set at the end of a range")
check(spaced.rangeOfCharacter(from: .letters, options: .anchored).location == NSNotFound, "a set at the start")
check(pair(spaced.rangeOfCharacter(from: CharacterSet(charactersIn: "\u{1F600}"), options: [], range: NSRange(location: 8, length: 3))) == [NSNotFound, 0], "half a pair is not its character")

// String.md Y4 and E4: host delimiters are members even where the encoder escapes them.
let hostSet = CharacterSet.urlHostAllowed
check("[a:b]/c:d]".trimmingCharacters(in: hostSet) == "/", "host delimiters in a character set")
check("a[b:c]".addingPercentEncoding(withAllowedCharacters: hostSet) == "a%5Bb%3Ac%5D", "delimiters in a host name")
check("[a[b:c]]".addingPercentEncoding(withAllowedCharacters: hostSet) == "[a%5Bb:c%5D]", "delimiters in an IP literal")

// Canonical composition preserves a trailing jamo after a preformed Hangul LV syllable.
let mixedHangul = "\u{1100}\u{1161}\u{11A8}\u{AC00}\u{11A8}\u{AC01}\u{11A8}"
let hangulUnits: [UInt16] = [0xAC01, 0xAC01, 0xAC01, 0x11A8]
check(Array(mixedHangul.precomposedStringWithCanonicalMapping.utf16) == [0xAC01, 0xAC00, 0x11A8, 0xAC01, 0x11A8],
      "canonical composition distinguishes conjoining jamo from preformed syllables")
check(Array(mixedHangul.precomposedStringWithCompatibilityMapping.utf16) == hangulUnits, "compatibility composition of jamo and syllables")
let splitSyllable = "\u{D788}\u{11C2}"
let jamo = splitSyllable.decomposedStringWithCanonicalMapping
check(Array(splitSyllable.precomposedStringWithCanonicalMapping.utf16) == [0xD788, 0x11C2],
      "a preformed LV syllable keeps a trailing jamo separate")
check(Array(jamo.utf16) == [0x1112, 0x1175, 0x11C2], "decomposition preserves the trailing jamo")
check(Array(jamo.precomposedStringWithCanonicalMapping.utf16) == [0xD7A3], "a leading jamo starts a full composition")
check(Array("\u{9C7}\u{9BE}".precomposedStringWithCanonicalMapping.utf16) == [0x9CB], "class zero combining vowel")

// Lossy ASCII replaces each non-ASCII scalar, including marks on either side of a base.
check("\u{308}n\u{303}\u{323}\u{1F600}".data(using: .ascii, allowLossyConversion: true) == Data([0xFF, 0x6E, 0xFF, 0xFF, 0xFF]),
      "lossy ASCII keeps the base and replaces each mark and supplementary scalar once")

// Strict conversion and its queries agree for decomposed and unmappable text.
for (encoding, composedByte, substitute) in [
    (String.Encoding.isoLatin1, UInt8(0xE9), UInt8(0x3F)),
    (.macOSRoman, 0xBC, 0x3F),
    (.windowsCP1252, 0xE9, 0x3F)
] {
    let decomposed = "e\u{301}"
    check(decomposed.data(using: encoding) == Data([composedByte]), "strict canonical composition in \(encoding)")
    check(decomposed.canBeConverted(to: encoding), "convertibility after canonical composition in \(encoding)")
    check(decomposed.lengthOfBytes(using: encoding) == 1, "byte count after canonical composition in \(encoding)")
    check(decomposed.data(using: encoding, allowLossyConversion: true) == Data([composedByte]),
          "lossy conversion preserves a composed byte in \(encoding)")

    let unmappable = "Xq\u{301}Z"
    check(unmappable.data(using: encoding) == nil, "strict conversion of unencodable text in \(encoding)")
    check(!unmappable.canBeConverted(to: encoding), "unencodable text fails convertibility in \(encoding)")
    check(unmappable.lengthOfBytes(using: encoding) == 0, "no bytes for a failed conversion in \(encoding)")
    check(unmappable.data(using: encoding, allowLossyConversion: true) == Data([0x58, 0x71, substitute, 0x5A]),
          "lossy conversion preserves the base and substitutes the mark in \(encoding)")
    check("q\u{323}".data(using: encoding, allowLossyConversion: true) == Data([0x71, substitute]),
          "lossy conversion substitutes an unrelated mark in \(encoding)")
}
check("\u{81}\u{1F600}".data(using: .windowsCP1252, allowLossyConversion: true) == Data([0x3F, 0x3F, 0x3F]),
      "Windows-1252 substitutes undefined controls and both UTF-16 units of supplementary scalars")

// The toolchain's ICU EUC-JP converter includes JIS X 0212 (code set 3).
let euc = "a\u{3042}\u{FF71}\u{3B1}"
check(euc.data(using: .japaneseEUC).map { [UInt8]($0) } == [0x61, 0xA4, 0xA2, 0x8E, 0xB1, 0xA6, 0xC1], "Japanese EUC bytes")
check(String(data: Data([0x61, 0xA4, 0xA2, 0x8E, 0xB1, 0xA6, 0xC1]), encoding: .japaneseEUC) == euc, "Japanese EUC read back")
check("\u{E9}".data(using: .japaneseEUC) == Data([0x8F, 0xAB, 0xB1]) && "x\u{E9}".canBeConverted(to: .japaneseEUC), "code set 3 written")
check("x\u{E9}\u{1F600}".data(using: .japaneseEUC, allowLossyConversion: true) == Data([0x78, 0x8F, 0xAB, 0xB1, 0xF4, 0xFE]), "lossy Japanese EUC")
check(String(data: Data([0x8F, 0xAB, 0xB1]), encoding: .japaneseEUC) == "\u{E9}", "code set 3 read")
check("\u{3042}a".lengthOfBytes(using: .japaneseEUC) == 3 && "\u{E9}".lengthOfBytes(using: .japaneseEUC) == 3, "Japanese EUC length")
check("\u{3042}a".maximumLengthOfBytes(using: .japaneseEUC) == 6 && "".maximumLengthOfBytes(using: .japaneseEUC) == 0, "Japanese EUC maximum length")

// Separate the BMP and supplementary scalars to verify the converter's substitutions.
let mixedJapanese = "\u{E9}\u{3042}\u{1F600}\u{30A2}"
let japaneseSlice = ("前" + mixedJapanese + "後").dropFirst().dropLast()
for (encoding, expected) in [
    (String.Encoding.japaneseEUC, Data([0x8F, 0xAB, 0xB1, 0xA4, 0xA2, 0xF4, 0xFE, 0xA5, 0xA2])),
    (.shiftJIS, Data([0xFC, 0xFC, 0x82, 0xA0, 0xFC, 0xFC, 0x83, 0x41]))
] {
    check(mixedJapanese.data(using: encoding) == nil, "strict conversion of mixed text in \(encoding)")
    check(mixedJapanese.data(using: encoding, allowLossyConversion: true) == expected, "lossy substitutions in \(encoding)")
    check(japaneseSlice.data(using: encoding) == nil, "strict conversion of a slice in \(encoding)")
    check(japaneseSlice.data(using: encoding, allowLossyConversion: true) == expected, "lossy substitutions inside a slice in \(encoding)")
}

let mixedEUC: [UInt8] = [0x41, 0xA4, 0xA2, 0x8E, 0xB1, 0x43]
let decodedEUC = String(data: Data(mixedEUC), encoding: .japaneseEUC)
check(decodedEUC.map { Array($0.utf16) } == [0x41, 0x3042, 0xFF71, 0x43]
      && String(data: Data([0x41, 0xA4, 0x22, 0x43]), encoding: .japaneseEUC) == nil, "Japanese EUC pair boundaries")
check(String(data: Data(mixedEUC + [0x8E]), encoding: .japaneseEUC) == nil, "Japanese EUC incomplete last pair")

// String.md E18: comparison and search share folding's language prefix rule.
let capitalI = "I"
for (identifier, folded) in [("trv_TW", "\u{131}"), ("azb_IR", "\u{131}"), ("tk", "i")] {
    let locale = Locale(identifier: identifier)
    check(capitalI.folding(options: .caseInsensitive, locale: locale) == folded, "folding I in \(identifier)")
    check(capitalI.compare(folded, options: .caseInsensitive, locale: locale) == .orderedSame, "comparing I in \(identifier)")
    let match = capitalI.range(of: folded, options: .caseInsensitive, locale: locale)
    check(match == capitalI.startIndex..<capitalI.endIndex, "finding folded I in \(identifier)")
}

// E18: a match for both forms of I must include the combining dot and keep the slice's indices.
let dottedSlice = "😀II\u{307}!".dropFirst().dropLast()
for identifier in ["trv_TW", "azb_IR"] {
    let locale = Locale(identifier: identifier)
    let expected = "\u{131}i"
    check(dottedSlice.folding(options: .caseInsensitive, locale: locale) == expected, "folding both forms of I in \(identifier)")
    check(dottedSlice.range(of: expected, options: .caseInsensitive, locale: locale) == dottedSlice.startIndex..<dottedSlice.endIndex,
          "matching both forms of I in \(identifier)")
}

// String.md X16: the unaccented side must not get ahead while the other
// side still has a combining mark in its comparison buffer.
let english = Locale(identifier: "en_US")
check("côté".compare("cote", locale: english) == .orderedDescending, "accent in the receiver")
check("cote".compare("côté", locale: english) == .orderedAscending, "accent in the argument")
check("fîle2".compare("file10", locale: english) == .orderedDescending, "difference after an accent")
check("file10".compare("fîle2", locale: english) == .orderedAscending, "reverse difference after an accent")
check("file10".compare("fîle2", options: .numeric, locale: english) == .orderedDescending, "reverse numeric difference after an accent")
check("fîle2".compare("file10", options: .numeric, locale: english) == .orderedAscending, "numeric difference after an accent")

// String.md X16: the text with the expansion sorts last at an ASCII
// mismatch and after equal numeric runs. Check slices too.
for (left, right, options) in [("zß", "zst", String.CompareOptions.caseInsensitive),
                               ("ß7é", "ss07è", [.caseInsensitive, .numeric])] {
    check(left.compare(right, options: options, locale: english) == .orderedDescending, "receiver fold in \(left) vs \(right)")
    check(right.compare(left, options: options, locale: english) == .orderedAscending, "argument fold in \(right) vs \(left)")
    let a = ("a" + left).dropFirst(), b = ("z" + right).dropFirst()
    check(a.compare(b, options: options, locale: english) == .orderedDescending, "receiver fold in slice \(a)")
    check(b.compare(a, options: options, locale: english) == .orderedAscending, "argument fold in slice \(b)")
}

// String.md X23: the argument's pending fold and the receiver's are asymmetric.
for options: String.CompareOptions in [.caseInsensitive, [.caseInsensitive, .literal]] {
    check("sT".compare("ß", options: options) == .orderedSame, "argument expansion skips the second difference")
    check("ß".compare("sT", options: options) == .orderedAscending, "reverse expansion difference")
    check("SS".compare("ß", options: options) == .orderedSame, "both capitals match the expansion")
    let slice = "😀StSSst!".dropFirst().dropLast()
    let first = slice.startIndex..<slice.index(slice.startIndex, offsetBy: 2)
    let last = slice.index(slice.endIndex, offsetBy: -2)..<slice.endIndex
    check(slice.range(of: "ß", options: options) == first, "argument expansion at the start of a slice")
    check(slice.range(of: "ß", options: options.union(.backwards)) == last, "argument expansion at the end of a slice")
    check(slice.range(of: "ß", options: options.union(.anchored)) == first, "anchored expansion")
    check(slice.range(of: "ß", options: options.union([.backwards, .anchored])) == last, "backwards anchored expansion")
    check("foo".range(of: "ﬃ", options: options) == "foo".startIndex..<"foo".endIndex, "three-character argument expansion")
    check("ffi".range(of: "ﬃ", options: options) == "ffi".startIndex..<"ffi".endIndex, "full three-character expansion")
    check("off".range(of: "ﬃ", options: options) == nil, "first element must match")
    check("ff".range(of: "ﬃ", options: options) == nil, "short receiver cannot consume the expansion")
    check("ﬃ".range(of: "foo", options: options) == nil, "receiver expansion still compares the second element")
    check("sTx".compare("ßy", options: options) == .orderedAscending, "comparison resumes after the expansion")
}

// X5: a supplementary mark can occupy the first two units of the comparison range.
let marked = "z\u{1D165}a"
let markStart = marked.unicodeScalars.index(after: marked.startIndex)
check(marked.compare("\u{1D165}b", range: markStart..<marked.endIndex, locale: english) == .orderedAscending, "collation stays inside the range at a supplementary mark")

// String.md X14: a match must not leave the emoji modifier behind.
let hand = "\u{1F44B}", modified = hand + "\u{1F3FD}"
check(modified.range(of: hand, locale: english) == nil, "localized search for a base emoji")
check(modified.replacingOccurrences(of: hand, with: "x") == modified, "replacement before an emoji modifier")
check(modified.replacingOccurrences(of: hand, with: "x", options: .literal) == "x\u{1F3FD}", "literal replacement before an emoji modifier")
check(modified.compare(hand, options: .diacriticInsensitive) == .orderedSame, "ignoring an emoji modifier")

// String.md [CmpOpt]: both modifiers apply together.
let regexText = "Aa-a"
let regexOptions: String.CompareOptions = [.regularExpression, .anchored, .caseInsensitive]
check(regexText.range(of: "a+", options: regexOptions) == regexText.startIndex..<regexText.index(regexText.startIndex, offsetBy: 2), "anchored case-insensitive search")
check(regexText.replacingOccurrences(of: "a+", with: "x", options: regexOptions) == "x-a", "anchored case-insensitive replacement")

// String.md Y18 and X24: the extra comparison options leave regex matching unchanged.
let regexLiteralText = "aa"
check(regexLiteralText.range(of: "a+", options: [.regularExpression, .literal]) == regexLiteralText.startIndex..<regexLiteralText.endIndex, "literal option leaves regex syntax active")
check("ａ".replacingOccurrences(of: "a", with: "x", options: [.regularExpression, .anchored, .widthInsensitive]) == "ａ", "anchored regex replacement preserves width differences")
check("aaa".replacingOccurrences(of: "aa", with: "x", options: [.regularExpression, .backwards]) == "xa", "regex replacement resolves overlaps from the start")

// String.md X15: the capture count sets the width of a group reference.
check("abc".replacingOccurrences(of: "(b)(c)", with: "$02/$3/\\$1/\\", options: .regularExpression) == "abc2//$1/", "one-digit template references and escapes")
check("abcdefghij".replacingOccurrences(of: "(a)(b)(c)(d)(e)(f)(g)(h)(i)(j)", with: "$10$01$11", options: .regularExpression) == "ja", "two-digit template references")

// String.md X2: non-lossy ASCII counts escapes per UTF-16 code unit.
check(" \t\r\n~\\".lengthOfBytes(using: .nonLossyASCII) == 7, "non-lossy ASCII literal characters and backslash")
check("\0\u{1F}\u{7F}\u{FF}".lengthOfBytes(using: .nonLossyASCII) == 16, "non-lossy ASCII octal escapes")
check("\u{100}\u{1F600}".lengthOfBytes(using: .nonLossyASCII) == 18, "non-lossy ASCII Unicode escapes")

// A search must fit in its range, even when the target ends in NUL.
let withZero = "ba\0"
let beforeZero = withZero.startIndex..<withZero.index(before: withZero.endIndex)
check(withZero.range(of: "a\0", range: beforeZero, locale: english) == nil, "localized match ends outside the search range")
check(withZero.replacingOccurrences(of: "a\0", with: "x", range: beforeZero) == withZero, "replacement respects the NUL boundary")
check(withZero.replacingOccurrences(of: "a\0", with: "x") == "bx", "replacement includes an actual NUL")
check("ß".replacingOccurrences(of: "ss", with: "x", options: .caseInsensitive) == "x", "fold finishes at the end of the range")

// String.md X17: preserve UTF-16 across fields and count the input limit in units.
let smileUnits = Array("😀".utf16)
check(String(format: "é%C%C%d", smileUnits[0], smileUnits[1], 7) == "é😀7", "surrogate pair across two Unicode conversions")
check(String(format: "%C/%C", smileUnits[0], smileUnits[1]) == "\u{FFFD}/\u{FFFD}", "separated surrogate halves")
let wideFields = (smileUnits + [0x61, 0, 0x62, 0]).withUnsafeBufferPointer { buffer in
    String(format: "[%4.2S][%-5.6S][%.0S]", buffer.baseAddress!, buffer.baseAddress!, buffer.baseAddress!)
}
check(wideFields == "[  😀][😀a  ][]", "UTF-16 precision, padding and termination")
check(String(format: "[%3$*1$.*2$f]", locale: nil, 7, 2, 3.5) == "[   3.50]", "positional width and precision")
check(String(format: "[%2$*1$d][%1$d]", arguments: [4, 7]) == "[   7][4]", "reused positional width")
check(String(format: "[%-05d][%0-5d]", locale: english, 7, 7) == "[7    ][7    ]", "left alignment overrides localized zero padding")

// String.md E8: preserve grouping in positional fields from an argument array.
// French and Swedish use different nonbreaking spaces.
for (identifier, expected) in [("fr_FR", "1\u{202F}234,50"), ("sv_SE", "1\u{A0}234,50")] {
    let locale = Locale(identifier: identifier)
    let formatted = String(format: "%2$.*1$f", locale: locale, arguments: [2, 1234.5])
    check(formatted == expected, "fraction grouping in \(identifier)")
}
for (identifier, expected) in [("de_AT", "9.876.543"), ("en_IN", "98,76,543")] {
    let locale = Locale(identifier: identifier)
    let formatted = String(format: "%1$ld|%1$ld", locale: locale, arguments: [9876543])
    check(formatted == expected + "|" + expected, "repeated integer grouping in \(identifier)")
}

// String.md E11: a locale sign-extends the narrowed value before formatting it as unsigned.
let unsignedFields = "%hhu|%hu|%u"
let signBits: [any CVarArg] = [Int32(128), Int32(32768), Int32.min]
check(String(format: unsignedFields, locale: english, arguments: signBits)
      == "18,446,744,073,709,551,488|18,446,744,073,709,518,848|18,446,744,071,562,067,968", "localized unsigned sign bits")
check(String(format: unsignedFields, locale: nil, arguments: signBits)
      == "128|32768|2147483648", "unsigned sign bits without a locale")
check(String(format: unsignedFields, locale: english, Int32(127), Int32(32767), Int32.max)
      == "127|32,767|2,147,483,647", "localized unsigned values below the sign bits")

// String.md X19: each C field is decoded before appending the next field.
check(String(format: "[%3c][%-3c][%C]", 0, 0, 0) == "[  ][][\0]", "C terminators and a UTF-16 zero")
check(String(format: "%c%c", 0xC3, 0xA9) == "\u{C3}\u{A9}", "independent eight-bit character fields")
let byteFields = [UInt8](arrayLiteral: 0x41, 0x8E, 0x42, 0).withUnsafeBufferPointer { buffer in
    String(format: "[%4.2s][%-5s]", buffer.baseAddress!, buffer.baseAddress!)
}
check(byteFields == "[  Aé][AéB  ]", "system encoding and byte precision of a C string")

// String.md X20: localize the radix point of a C floating-point conversion.
let german = Locale(identifier: "de_DE")
check(String(format: "[%10.2a][%A]", locale: german, 1.25, -1.5) == "[ 0x1,40p+0][-0X1,8P+0]", "hexadecimal fractions with a comma")
check(String(format: "%a|%a", locale: Locale(identifier: "ar_EG"), 1.5, 2.0) == "0x1٫8p+0|0x1p+1", "only the hexadecimal radix point is localized")
check(String(format: "%a|%A", locale: nil, 1.5, 1.25) == "0x1.8p+0|0X1.4P+0", "hexadecimal fractions without a locale")
check(String(format: "%a|%A|%a", locale: german, Double.infinity, -Double.infinity, Double.nan) == "inf|-INF|nan", "hexadecimal special values")

print("checks: \(checks)")
