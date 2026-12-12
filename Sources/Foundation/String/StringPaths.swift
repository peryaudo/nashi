// SPDX-License-Identifier: Apache-2.0
// The members that read text as a path
// (https://developer.apple.com/documentation/foundation/nsstring/pathcomponents and the pages
// of the eight members beside it). The rules are those the pages' tables and the oracle give
// (docs/spec/Foundation/NSString.md, D51 to D59 and O-P). What an extension is and how a component
// is appended are in ThirdParty/swift-foundation/Sources/Foundation/PathStrings.swift.

private let slash: UInt8 = 0x2F

private func text(_ bytes: some Sequence<UInt8>) -> String {
    String(decoding: Array(bytes), as: UTF8.self)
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

func appendingPathExtension(_ pathExtension: String, to path: String) -> String? {
    var bytes = Array(path.utf8)
    guard let end = bytes.lastIndex(where: { $0 != slash }), isValidPathExtension(pathExtension) || pathExtension.isEmpty else {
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
