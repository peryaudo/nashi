// SPDX-License-Identifier: Apache-2.0
// Written for tools/thirdparty-similarity: the file that stands for another project's. It is
// compared, never compiled. NamesChanged.swift holds `wrap(_:)` with its names changed.

public struct LineWrapper {
    public var width: Int
    public var indent: String

    public init(width: Int, indent: String = "") {
        self.width = width
        self.indent = indent
    }

    public func wrap(_ text: String) -> [String] {
        var lines: [String] = []
        var line = indent
        var length = indent.count
        for word in text.split(separator: " ", omittingEmptySubsequences: true) {
            let needed = length == indent.count ? word.count : word.count + 1
            if length + needed > width, length > indent.count {
                lines.append(line)
                line = indent
                length = indent.count
            }
            if length > indent.count {
                line.append(" ")
                length += 1
            }
            line.append(contentsOf: word)
            length += word.count
        }
        if length > indent.count { lines.append(line) }
        return lines
    }
}
