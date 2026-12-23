// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func compare(_ r: Recorder, _ key: String, _ a: UITraitCollection, _ b: UITraitCollection) {
    r.record(key, [a == b, b == a, a != b, a.isEqual(b), a === b, a.hash == b.hash])
}

@MainActor
func probe_UIKit_UITraitCollection_equality_extra_trait(_ r: Recorder) {
    let small = UITraitCollection(userInterfaceStyle: .light)
    let large = UITraitCollection(traitsFrom: [small, UITraitCollection(legibilityWeight: .regular)])
    compare(r, "extra", small, large)
    r.record("notAnObject", small.isEqual("light"))
}
