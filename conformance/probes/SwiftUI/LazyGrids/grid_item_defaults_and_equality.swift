// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_LazyGrids_grid_item_defaults_and_equality(_ r: Recorder) {
    let plain = GridItem()
    r.record("plainIsDefaultFlexible", plain.size == GridItem.Size.flexible(minimum: 10, maximum: .infinity))
    r.record("plainIsZeroMinimum", plain.size == GridItem.Size.flexible(minimum: 0))
    r.record("plainHasNoSpacing", plain.spacing == nil)
    r.record("plainHasNoAlignment", plain.alignment == nil)
    r.record("sameItems", GridItem(.fixed(20), spacing: 3) == GridItem(.fixed(20), spacing: 3))
    r.record("differentSpacing", GridItem(.fixed(20), spacing: 3) == GridItem(.fixed(20), spacing: 4))
    r.record("nilAgainstZeroSpacing", GridItem(.fixed(20)) == GridItem(.fixed(20), spacing: 0))
    r.record("differentAlignment", GridItem(.fixed(20), alignment: .top) == GridItem(.fixed(20), alignment: .center))
    r.record("adaptiveDefaultMaximum", GridItem.Size.adaptive(minimum: 30) == .adaptive(minimum: 30, maximum: .infinity))
    r.record("kindsDiffer", GridItem.Size.fixed(30) == .adaptive(minimum: 30, maximum: 30))
    var changed = GridItem(.adaptive(minimum: 40), spacing: 7, alignment: .leading)
    changed.spacing = nil
    r.record("changedEqualsBuilt", changed == GridItem(.adaptive(minimum: 40), alignment: .leading))
}
