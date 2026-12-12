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
// `CFStringConvertIANACharSetNameToEncoding` of `Sources/CoreFoundation/CFStringUtilities.c`. Changed by
// Nashi: written in Swift; the encodings that Foundation converts are told from the others, which are
// only known; and where upstream asks the converters of ICU, which the target lacks, the aliases of the
// IANA registry (https://www.iana.org/assignments/character-sets) for US-ASCII and ISO-8859-1 are
// looked up, and every name is compared as ICU compares them, without hyphens, underscores and spaces.

import FoundationEssentials

internal enum NamedEncoding {
    case implemented(String.Encoding)
    /// An encoding upstream converts and Foundation does not yet.
    case known
    /// Mac Roman, whose value upstream is 0, the one its reader of property lists takes for a failure.
    case macRoman

    /// Nil for a name that is no encoding's.
    init?(name: String) {
        let name = name.lowercased()
        if let found = NamedEncoding(canonicalName: name) {
            self = found
            return
        }
        let plain = NamedEncoding.withoutSeparators(name)
        let canonical = (NamedEncoding.names.keys + ["macintosh"]).first { NamedEncoding.withoutSeparators($0) == plain }
            ?? NamedEncoding.aliases.first { $0.value.contains { NamedEncoding.withoutSeparators($0) == plain } }?.key
        guard let canonical, let found = NamedEncoding(canonicalName: canonical) else {
            return nil
        }
        self = found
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
            self = encoding.map { .implemented($0) } ?? .known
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
        case 28592...28606, 65000: self = .known
        case _ where NamedEncoding.codePages.contains(page): self = .known
        default: return nil
        }
    }

    /// The digits after the prefix, 0 without any, or nil for another prefix.
    private static func number(after prefix: String, in name: String) -> Int? {
        guard name.hasPrefix(prefix) else {
            return nil
        }
        return Int(name.dropFirst(prefix.count).prefix { $0 >= "0" && $0 <= "9" }) ?? 0
    }

    private static func withoutSeparators(_ name: String) -> String {
        name.filter { $0 != "-" && $0 != "_" && $0 != " " }
    }

    private static let codePages: Set<Int> = [
        10001, 10002, 10003, 10004, 10005, 10006, 10007, 10021, 10008, 10029, 10081, 10082, 10079, 10010, 10017,
        437, 737, 775, 850, 851, 852, 855, 857, 860, 861, 862, 863, 864, 865, 866, 869, 874, 932, 936, 949, 950,
        1252, 1250, 1251, 1253, 1254, 1255, 1256, 1257, 1258, 1361, 54936, 50221, 50227, 50225,
        51932, 51936, 51950, 51949, 20866, 52936, 21866, 37,
    ]

    /// Nil for an encoding that is only known.
    private static let names: [String: String.Encoding?] = {
        var names: [String: String.Encoding?] = [
            "utf-8": .utf8, "utf-16": .utf16, "utf-16be": .utf16BigEndian, "utf-16le": .utf16LittleEndian,
            "utf-32": .utf32, "utf-32be": .utf32BigEndian, "utf-32le": .utf32LittleEndian, "us-ascii": .ascii,
            "iso-8859-1": .isoLatin1,
        ]
        let known = [
            "utf-7", "japanese", "trad-chinese", "korean", "arabic", "hebrew", "greek", "cyrillic", "devanagari", "gurmukhi",
            "gujarati", "oriya", "bengali", "tamil", "telugu", "kannada", "malayalam", "sinhalese", "burmese", "khmer", "thai",
            "laotian", "georgian", "armenian", "simp-chinese", "tibetan", "mongolian", "ethiopic", "centraleurroman",
            "vietnamese", "symbol", "dingbats", "turkish", "croatian", "icelandic", "romanian", "celtic", "gaelic", "farsi",
            "ukrainian", "inuit", "gb18030", "iso-2022-jp", "iso-2022-jp-2", "iso-2022-jp-1", "iso-2022-jp-3", "iso-2022-cn",
            "iso-2022-cn-ext", "iso-2022-kr", "euc-jp", "gb2312", "euc-tw", "euc-kr", "shift_jis", "koi8-r", "big5",
            "roman-latin1", "hz-gb-2312", "big5-hkscs", "viscii", "koi8-u", "utf7-imap", "x-nextstep", "ibm037",
        ]
        for name in known {
            names.updateValue(nil, forKey: name)
        }
        return names
    }()

    private static let aliases = [
        "us-ascii": ["iso-ir-6", "ansi_x3.4-1968", "ansi_x3.4-1986", "iso_646.irv:1991", "iso646-us", "us", "ibm367", "csascii"],
        "iso-8859-1": ["iso_8859-1:1987", "iso-ir-100", "latin1", "l1", "ibm819", "csisolatin1"],
    ]
}
