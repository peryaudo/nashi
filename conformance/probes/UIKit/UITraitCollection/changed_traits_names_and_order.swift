// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_changed_traits_names_and_order(_ r: Recorder) {
    let a = UITraitCollection(traitsFrom: [
        UITraitCollection(userInterfaceStyle: .light),
        UITraitCollection(displayScale: 2),
        UITraitCollection(preferredContentSizeCategory: .large),
        UITraitCollection(horizontalSizeClass: .compact)
    ])
    let b = a.modifyingTraits { traits in
        traits.horizontalSizeClass = .regular
        traits.preferredContentSizeCategory = .small
        traits.userInterfaceStyle = .dark
    }
    r.record("forward", b.changedTraits(from: a).map { $0.name })
    r.record("backward", a.changedTraits(from: b).map { $0.name })
    r.record("same", a.changedTraits(from: a).map { $0.name })
    r.record("nil", a.changedTraits(from: nil).map { $0.name })
}
