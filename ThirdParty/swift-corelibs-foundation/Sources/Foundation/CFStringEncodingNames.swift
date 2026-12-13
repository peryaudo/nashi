// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2005-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The encoding a name of the IANA registry stands for. Adapted from
// swiftlang/swift-corelibs-foundation at the tag swift-6.4.3-RELEASE: `__CFKnownEncodingList`,
// `__CFWindowsCPList`, `__CFCanonicalNameList`, `__CFStringEncodingGetFromWindowsCodePage` and
// `__CFStringEncodingGetFromCanonicalName` of `Sources/CoreFoundation/CFStringEncodingDatabase.c`, and
// `CFStringConvertIANACharSetNameToEncoding` of `Sources/CoreFoundation/CFStringUtilities.c` and
// `__CFStringEncodingGetFromICUName` of `Sources/CoreFoundation/CFICUConverters.c`. Changed by
// Nashi: written in Swift, using the toolchain's ICU for aliases and distinguishing encodings
// Foundation converts from those it only knows by name.

internal import _FoundationICU
import FoundationEssentials

internal enum NamedEncoding {
    case implemented(String.Encoding)
    /// DOS and Windows single-byte pages, including their ICU aliases.
    case singleByte(Int)
    /// A canonical converter name, never the spelling supplied by the document.
    case icu(String)
    /// An encoding upstream converts and Foundation does not yet.
    case known
    /// Mac Roman, whose value upstream is 0, the one its reader of property lists takes for a failure.
    case macRoman

    /// Nil for a name that is no encoding's.
    init?(name: String) {
        let name = name.lowercased()
        if let encoding = NamedEncoding(canonicalName: name) ?? NamedEncoding.fromICU(name) {
            self = encoding
        } else if name.hasPrefix("ms950") {
            self.init(codePage: 950)
        } else {
            return nil
        }
    }

    private static func fromICU(_ name: String) -> NamedEncoding? {
        if let page = windowsCodePage(name) {
            return NamedEncoding(codePage: page)
        }
        var status = U_ZERO_ERROR
        guard swift_ucnv_countAliases(name, &status) > 0 else { return nil }
        for standard in ["WINDOWS", "JAVA", "MIME"] {
            guard let pointer = swift_ucnv_getStandardName(name, standard, &status) else { continue }
            let preferred = String(cString: pointer).lowercased()
            if standard == "WINDOWS", let page = windowsCodePage(preferred) {
                return NamedEncoding(codePage: page)
            }
            if !name.hasPrefix(preferred), let encoding = NamedEncoding(canonicalName: preferred) {
                return encoding
            }
        }
        return nil
    }

    private static func windowsCodePage(_ name: String) -> Int? {
        let prefix = "windows-"
        guard name.hasPrefix(prefix), let page = Int(name.dropFirst(prefix.count)), page != 0 else { return nil }
        return page
    }

    private init?(canonicalName name: String) {
        if let part = NamedEncoding.number(after: "iso-8859-", in: name) {
            guard 1...16 ~= part else {
                return nil
            }
            self.init(codePage: 28590 + part)
        } else if let page = NamedEncoding.number(after: "cp", in: name) ?? NamedEncoding.number(after: "windows-", in: name) {
            self.init(codePage: page)
        } else if name.hasPrefix("macintosh") {
            self = .macRoman
        } else if let encoding = NamedEncoding.names[name.hasPrefix("x-mac-") ? String(name.dropFirst(6)) : name] {
            // Upstream rejects a zero table value. Only the direct prefix check above accepts it.
            if case .macRoman = encoding { return nil }
            self = encoding
        } else {
            return nil
        }
    }

    private init?(codePage page: Int) {
        switch page {
        case 65001: self = .implemented(.utf8)
        case 1200: self = .implemented(.utf16)
        case 1201: self = .implemented(.utf16BigEndian)
        case 65005: self = .implemented(.utf32)
        case 65006: self = .implemented(.utf32BigEndian)
        case 10000: self = .macRoman
        case 20127: self = .implemented(.ascii)
        case 28591: self = .implemented(.isoLatin1)
        case 28592...28606: self = .icu("ISO-8859-\(page - 28590)")
        case 65000: self = .icu("utf-7")
        case 437, 737, 775, 850, 851, 852, 855, 857, 860...866, 869, 874, 1250...1258:
            self = .singleByte(page)
        case _ where NamedEncoding.codePages.contains(page):
            self = Self.converter("windows-\(page)") ?? Self.converter("cp\(page)") ?? .known
        default: return nil
        }
    }

    private static func converter(_ name: String) -> NamedEncoding? {
        var status = U_ZERO_ERROR
        return swift_ucnv_countAliases(name, &status) > 0 ? .icu(name) : nil
    }

    /// The digits after the prefix, 0 without any, or nil for another prefix.
    private static func number(after prefix: String, in name: String) -> Int? {
        guard name.hasPrefix(prefix) else {
            return nil
        }
        return Int(name.dropFirst(prefix.count).prefix { $0 >= "0" && $0 <= "9" }) ?? 0
    }

    private static let codePages: Set<Int> = [
        10001, 10002, 10003, 10004, 10005, 10006, 10007, 10021, 10008, 10029, 10081, 10082, 10079, 10010, 10017,
        932, 936, 949, 950, 1361, 54936, 50221, 50227, 50225,
        51932, 51936, 51950, 51949, 20866, 52936, 21866, 37,
    ]

    private static let names: [String: NamedEncoding] = {
        var names: [String: NamedEncoding] = [
            "macintosh": .macRoman, "us-ascii": .implemented(.ascii), "utf-8": .implemented(.utf8),
            "utf-16": .implemented(.utf16), "utf-16be": .implemented(.utf16BigEndian), "utf-16le": .implemented(.utf16LittleEndian),
            "utf-32": .implemented(.utf32), "utf-32be": .implemented(.utf32BigEndian), "utf-32le": .implemented(.utf32LittleEndian),
        ]
        let mac = [
            "japanese", "trad-chinese", "korean", "arabic", "hebrew", "greek", "cyrillic", "devanagari", "gurmukhi",
            "gujarati", "oriya", "bengali", "tamil", "telugu", "kannada", "malayalam", "sinhalese", "burmese", "khmer", "thai",
            "laotian", "georgian", "armenian", "simp-chinese", "tibetan", "mongolian", "ethiopic", "centraleurroman",
            "vietnamese", "symbol", "dingbats", "turkish", "croatian", "icelandic", "romanian", "celtic", "gaelic", "farsi",
            "ukrainian", "inuit",
        ]
        for name in mac {
            names[name] = converter("x-mac-" + name) ?? .known
        }
        let known = [
            "utf-7", "gb18030", "iso-2022-jp", "iso-2022-jp-2", "iso-2022-jp-1", "iso-2022-jp-3", "iso-2022-cn",
            "iso-2022-cn-ext", "iso-2022-kr", "euc-jp", "gb2312", "euc-tw", "euc-kr", "shift_jis", "koi8-r", "big5",
            "roman-latin1", "hz-gb-2312", "big5-hkscs", "viscii", "koi8-u", "utf7-imap", "x-nextstep", "ibm037",
        ]
        for name in known {
            names[name] = converter(name) ?? .known
        }
        return names
    }()
}
