// SPDX-License-Identifier: Apache-2.0

/// The bundle of the icon set's files, version 1 (ThirdParty/material-symbols/README.md).
package struct SystemIconBundle: Sendable {
    package static let fileName = "rounded-24px.svgs"
    private static let header = "nashi-icon-bundle 1"

    /// The text of each file, by its name without the upstream directories.
    package let files: [String: Substring]

    package init(text: String) throws {
        var lines = text.split(separator: "\n", omittingEmptySubsequences: false)
        guard lines.first == Self.header[...], lines.last == "" else {
            throw SystemIconOutline.Malformed(description: "not a bundle of version 1 that ends with a line break")
        }
        lines.removeFirst()
        lines.removeLast()
        var files: [String: Substring] = [:]
        for line in lines {
            let fields = line.split(separator: "\t", omittingEmptySubsequences: false)
            guard fields.count == 2, let name = fields[0].split(separator: "/").last, name.hasSuffix(".svg"),
                  files.updateValue(fields[1], forKey: String(name)) == nil else {
                throw SystemIconOutline.Malformed(description: "unreadable or repeated line \(line.prefix(80))")
            }
        }
        self.files = files
    }
}
