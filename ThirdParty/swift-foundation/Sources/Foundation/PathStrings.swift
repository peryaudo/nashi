// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2023 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// What the extension of a path is, which characters it may not hold, and how a component is appended
// to a path. Adapted from swiftlang/swift-foundation, tag swift-6.4.3-RELEASE:
// `invalidExtensionScalars`, `validatePathExtension(_:)`, `pathExtension`,
// `_appendingPathComponent(_:)` and `_standardizingSlashes` of
// `Sources/FoundationEssentials/String/String+Path.swift`. Changed by Nashi: they are functions of the
// module Foundation that read the bytes of the text, without the separators of Windows, and
// `lastPathComponent(of:)` is that of Sources/Foundation/String/StringPaths.swift. What they answer is
// in docs/spec/Foundation/NSString.md (D55 to D57).

private let slash: UInt8 = 0x2F
private let dot: UInt8 = 0x2E

private let invalidExtensionScalars: Set<UInt32> = [0x20, 0x2F, 0x061C, 0x200E, 0x200F, 0x202A, 0x202B, 0x202C, 0x202D, 0x202E, 0x2066, 0x2067, 0x2068, 0x2069]

private func text(_ bytes: some Sequence<UInt8>) -> String {
    String(decoding: Array(bytes), as: UTF8.self)
}

/// Whether the text may be a path extension: it does not end with a period, and holds no character
/// of the list after its last period and no separator before it.
func isValidPathExtension(_ pathExtension: String) -> Bool {
    let bytes = Array(pathExtension.utf8)
    guard bytes.last != dot else {
        return false
    }
    if let lastDot = bytes.lastIndex(of: dot) {
        return !bytes[..<lastDot].contains(slash) && !text(bytes[(lastDot + 1)...]).unicodeScalars.contains { invalidExtensionScalars.contains($0.value) }
    }
    return !pathExtension.unicodeScalars.contains { invalidExtensionScalars.contains($0.value) }
}

func pathExtension(of path: String) -> String {
    let component = Array(lastPathComponent(of: path).utf8)
    guard component.last != dot, let lastDot = component.lastIndex(of: dot), lastDot != 0 else {
        return ""
    }
    if lastDot <= 2 && component[..<lastDot].allSatisfy({ $0 == dot }) {
        return ""
    }
    let result = text(component[(lastDot + 1)...])
    return isValidPathExtension(result) ? result : ""
}

/// Runs of separators made one, and a separator at the end dropped unless it is the whole path.
private func standardizingSeparators(_ path: String) -> String {
    var bytes: [UInt8] = []
    for byte in path.utf8 where !(byte == slash && bytes.last == slash) {
        bytes.append(byte)
    }
    if bytes.count > 1 && bytes.last == slash {
        bytes.removeLast()
    }
    return text(bytes)
}

func appendingPathComponent(_ component: String, to path: String) -> String {
    path.isEmpty ? standardizingSeparators(component) : standardizingSeparators(path + "/" + component)
}
