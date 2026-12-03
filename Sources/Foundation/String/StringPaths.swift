// SPDX-License-Identifier: Apache-2.0
// The members that read text as a path
// (https://developer.apple.com/documentation/foundation/nsstring/pathcomponents and the pages
// of the eight members beside it). The rules are those the pages' tables and the oracle give
// (docs/spec/Foundation/NSString.md, D51 to D59 and O-P); the characters an extension may not
// hold are those swift-foundation lists (Sources/FoundationEssentials/String/String+Path.swift
// of swiftlang/swift-foundation).

private let slash: UInt8 = 0x2F
private let dot: UInt8 = 0x2E

private let invalidExtensionScalars: Set<UInt32> = [0x20, 0x2F, 0x061C, 0x200E, 0x200F, 0x202A, 0x202B, 0x202C, 0x202D, 0x202E, 0x2066, 0x2067, 0x2068, 0x2069]

private func text(_ bytes: some Sequence<UInt8>) -> String {
    String(decoding: Array(bytes), as: UTF8.self)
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

func pathComponents(of path: String) -> [String] {
    let bytes = Array(path.utf8)
    guard !bytes.isEmpty else {
        return []
    }
    var result: [String] = []
    if bytes[0] == slash {
        result.append("/")
    }
    for piece in bytes.split(separator: slash) {
        result.append(text(piece))
    }
    if bytes.count > 1 && bytes.last == slash {
        result.append("/")
    }
    return result
}

func lastPathComponent(of path: String) -> String {
    let bytes = Array(path.utf8)
    guard let end = bytes.lastIndex(where: { $0 != slash }) else {
        return bytes.isEmpty ? "" : "/"
    }
    let start = bytes[..<end].lastIndex(of: slash).map { $0 + 1 } ?? 0
    return text(bytes[start...end])
}

func deletingLastPathComponent(of path: String) -> String {
    let bytes = Array(path.utf8)
    guard let end = bytes.lastIndex(where: { $0 != slash }) else {
        return bytes.isEmpty ? "" : "/"
    }
    guard let separator = bytes[..<end].lastIndex(of: slash) else {
        return ""
    }
    guard let parentEnd = bytes[..<separator].lastIndex(where: { $0 != slash }) else {
        return "/"
    }
    return text(bytes[...parentEnd])
}

private func isValidExtension(_ pathExtension: String) -> Bool {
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
    return isValidExtension(result) ? result : ""
}

func deletingPathExtension(of path: String) -> String {
    var bytes = Array(path.utf8)
    guard let end = bytes.lastIndex(where: { $0 != slash }) else {
        return bytes.isEmpty ? "" : "/"
    }
    bytes.removeSubrange((end + 1)...)
    let length = pathExtension(of: text(bytes)).utf8.count
    if length > 0 {
        bytes.removeLast(length + 1)
    }
    return text(bytes)
}

func appendingPathComponent(_ component: String, to path: String) -> String {
    path.isEmpty ? standardizingSeparators(component) : standardizingSeparators(path + "/" + component)
}

func appendingPathExtension(_ pathExtension: String, to path: String) -> String? {
    var bytes = Array(path.utf8)
    guard let end = bytes.lastIndex(where: { $0 != slash }), isValidExtension(pathExtension) || pathExtension.isEmpty else {
        return nil
    }
    guard !pathExtension.isEmpty else {
        return path
    }
    bytes.removeSubrange((end + 1)...)
    return text(bytes) + "." + pathExtension
}

func path(withComponents components: [String]) -> String {
    components.reduce("") { appendingPathComponent($1, to: $0) }
}

func isAbsolutePath(_ path: String) -> Bool {
    path.utf8.first == slash || path.utf8.first == 0x7E
}
