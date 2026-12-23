// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func compare(_ r: Recorder, _ key: String, _ a: UITraitCollection, _ b: UITraitCollection) {
    r.record(key, [a == b, b == a, a != b, a.isEqual(b), a === b, a.hash == b.hash])
}

@MainActor
func probe_UIKit_UITraitCollection_equality_merged_and_mutations(_ r: Recorder) {
    let merged = UITraitCollection(traitsFrom: [
        UITraitCollection(userInterfaceStyle: .dark),
        UITraitCollection(horizontalSizeClass: .regular)
    ])
    let made = UITraitCollection { traits in
        traits.horizontalSizeClass = .regular
        traits.userInterfaceStyle = .dark
    }
    compare(r, "mergedAndMade", merged, made)
    r.record("setCount", Set([merged, made]).count)
}
