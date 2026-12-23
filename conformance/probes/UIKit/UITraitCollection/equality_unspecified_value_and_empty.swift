// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func compare(_ r: Recorder, _ key: String, _ a: UITraitCollection, _ b: UITraitCollection) {
    r.record(key, [a == b, b == a, a != b, a.isEqual(b), a === b, a.hash == b.hash])
}

@MainActor
func probe_UIKit_UITraitCollection_equality_unspecified_value_and_empty(_ r: Recorder) {
    compare(r, "style", UITraitCollection(), UITraitCollection(userInterfaceStyle: .unspecified))
    compare(r, "scale", UITraitCollection(), UITraitCollection(displayScale: 0))
    compare(r, "category", UITraitCollection(), UITraitCollection(preferredContentSizeCategory: .unspecified))
    compare(r, "idiom", UITraitCollection(), UITraitCollection(userInterfaceIdiom: .unspecified))
}
