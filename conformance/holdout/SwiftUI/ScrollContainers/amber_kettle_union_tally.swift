// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ScrollContainers_amber_kettle_union_tally(_ r: Recorder) {
    var axes = Axis.Set.vertical
    axes.formUnion(.horizontal)
    r.record("union", Int(axes.rawValue))
    axes.subtract(.vertical)
    r.record("remaining", Int(axes.rawValue))
    r.record("overlap", Axis.Set.horizontal.isDisjoint(with: .vertical))
    var pins: PinnedScrollableViews = [.sectionFooters]
    pins.insert(.sectionHeaders)
    r.record("pins", Int(pins.rawValue))
    pins.remove(.sectionFooters)
    r.record("left", Int(pins.rawValue))
    r.record("kinds", [Axis.vertical, Axis.horizontal].map { $0.description })
    r.record("unequal", [ScrollIndicatorVisibility.hidden == .never, ScrollIndicatorVisibility.visible == .visible])
}
