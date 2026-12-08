// SPDX-License-Identifier: Apache-2.0
import Foundation

/// `swift-decls <file>...`: the report of tools/swift-decls/README.md on standard output, or a failure.
public func run(_ arguments: [String]) throws -> String {
    guard !arguments.isEmpty, !arguments.contains(where: { $0.hasPrefix("-") }) else {
        throw Failure("usage: swift-decls <file.swift>...")
    }
    guard Set(arguments).count == arguments.count else {
        throw Failure("a file is named twice")
    }
    var sources: [(path: String, source: String)] = []
    for path in arguments {
        var status = stat()
        guard lstat(path, &status) == 0 else {
            throw Failure("\(path) cannot be examined (\(String(cString: strerror(errno))))")
        }
        guard status.st_mode & S_IFMT == S_IFREG else {
            throw Failure("\(path) is not a regular file")
        }
        guard let data = FileManager.default.contents(atPath: path) else {
            throw Failure("\(path) cannot be read")
        }
        guard let source = String(data: data, encoding: .utf8) else {
            throw Failure("\(path) is not UTF-8")
        }
        sources.append((path, source))
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    return String(decoding: try encoder.encode(try scan(sources)), as: UTF8.self)
}
