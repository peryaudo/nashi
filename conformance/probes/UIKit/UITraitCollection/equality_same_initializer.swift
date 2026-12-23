// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func compare(_ r: Recorder, _ key: String, _ a: UITraitCollection, _ b: UITraitCollection) {
    r.record(key, [a == b, b == a, a != b, a.isEqual(b), a === b, a.hash == b.hash])
}

@MainActor
func probe_UIKit_UITraitCollection_equality_same_initializer(_ r: Recorder) {
    compare(r, "style", UITraitCollection(userInterfaceStyle: .dark), UITraitCollection(userInterfaceStyle: .dark))
    compare(r, "scale", UITraitCollection(displayScale: 2), UITraitCollection(displayScale: 2))
    compare(r, "different", UITraitCollection(userInterfaceStyle: .dark), UITraitCollection(userInterfaceStyle: .light))
    compare(r, "empty", UITraitCollection(), UITraitCollection())
}
