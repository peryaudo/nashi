// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_UITraitCollection_alternate_spellings(_ r: Recorder) {
    let _: ([UITraitCollection]) -> UITraitCollection = { UITraitCollection(traitsFromCollections: $0) }
    let _: (UIHDRHeadroomUsageLimit) -> UITraitCollection = { UITraitCollection(HDRHeadroomUsageLimit: $0) }
    r.record("compiled", true)
}
