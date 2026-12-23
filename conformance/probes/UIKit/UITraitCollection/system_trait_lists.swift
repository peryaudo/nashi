// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_system_trait_lists(_ r: Recorder) {
    r.record("color", UITraitCollection.systemTraitsAffectingColorAppearance.map { $0.name })
    r.record("colorIdentifiers", UITraitCollection.systemTraitsAffectingColorAppearance.map { $0.identifier })
    r.record("image", UITraitCollection.systemTraitsAffectingImageLookup.map { $0.name })
}
