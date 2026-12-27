// SPDX-License-Identifier: Apache-2.0

/// The bundle of the icon set's files, version 1 (ThirdParty/material-symbols/README.md).
package struct SystemIconBundle: Sendable {
    package static let fileName = "rounded-24px.svgs"
    private static let header = "nashi-icon-bundle 1"

    /// The text of each file, by its name without the upstream directories.
    package let files: [String: Substring]

    package init(text: String) throws {
        let lines = text.utf8.split(separator: 10, omittingEmptySubsequences: false)
        guard lines.first?.elementsEqual(Self.header.utf8) == true, lines.last?.isEmpty == true else {
            throw SystemIconOutline.Malformed(description: "not a bundle of version 1 that ends with a line break")
        }
        var files: [String: Substring] = [:]
        files.reserveCapacity(lines.count - 2)
        for line in lines.dropFirst().dropLast() {
            // Version 1 uses ASCII LF and TAB delimiters.
            let fields = line.split(separator: 9, omittingEmptySubsequences: false)
            guard fields.count == 2, !line.contains(13),
                  let name = fields[0].split(separator: 47).last,
                  name.suffix(4).elementsEqual(".svg".utf8),
                  files.updateValue(text[fields[1].startIndex..<fields[1].endIndex],
                                    forKey: String(decoding: name, as: UTF8.self)) == nil else {
                throw SystemIconOutline.Malformed(description: "unreadable or repeated line \(String(decoding: line.prefix(80), as: UTF8.self))")
            }
        }
        self.files = files
    }
}
