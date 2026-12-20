// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func palette() -> [(String, UIColor)] {
    [
        ("systemRed", .systemRed),
        ("systemOrange", .systemOrange),
        ("systemYellow", .systemYellow),
        ("systemGreen", .systemGreen),
        ("systemMint", .systemMint),
        ("systemTeal", .systemTeal),
        ("systemCyan", .systemCyan),
        ("systemBlue", .systemBlue),
        ("systemIndigo", .systemIndigo),
        ("systemPurple", .systemPurple),
        ("systemPink", .systemPink),
        ("systemBrown", .systemBrown),
        ("systemBackground", .systemBackground),
        ("secondarySystemBackground", .secondarySystemBackground),
        ("tertiarySystemBackground", .tertiarySystemBackground),
        ("systemGroupedBackground", .systemGroupedBackground),
        ("secondarySystemGroupedBackground", .secondarySystemGroupedBackground),
        ("tertiarySystemGroupedBackground", .tertiarySystemGroupedBackground),
        ("groupTableViewBackground", .groupTableViewBackground),
        ("systemFill", .systemFill),
        ("secondarySystemFill", .secondarySystemFill),
        ("tertiarySystemFill", .tertiarySystemFill),
        ("quaternarySystemFill", .quaternarySystemFill),
        ("label", .label),
        ("secondaryLabel", .secondaryLabel),
        ("tertiaryLabel", .tertiaryLabel),
        ("quaternaryLabel", .quaternaryLabel),
        ("placeholderText", .placeholderText),
        ("separator", .separator),
        ("opaqueSeparator", .opaqueSeparator),
        ("link", .link),
        ("tintColor", .tintColor),
        ("darkText", .darkText),
        ("lightText", .lightText),
        ("systemGray", .systemGray),
        ("systemGray2", .systemGray2),
        ("systemGray3", .systemGray3),
        ("systemGray4", .systemGray4),
        ("systemGray5", .systemGray5),
        ("systemGray6", .systemGray6)
    ]
}

func probe_UIKit_UIColor_semantic_equality_matrix(_ r: Recorder) {
    let colors = palette()
    r.record("names", colors.map { $0.0 })
    r.record("isEqual", colors.map { a in colors.map { b in a.1.isEqual(b.1) } })
    r.record("equals", colors.map { a in colors.map { b in a.1 == b.1 } })
    r.record("notEquals", colors.map { a in colors.map { b in a.1 != b.1 } })
    r.record("hashEqual", colors.map { a in colors.map { b in a.1.hash == b.1.hash } })
    r.record("setCount", colors.map { a in colors.map { b in Set([a.1, b.1]).count } })
}
