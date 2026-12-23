// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_undeclared_trait_members(_ r: Recorder) {
    let _: (UITraitCollection) -> UISplitViewController.LayoutEnvironment = { $0.splitViewControllerLayoutEnvironment }
    let _: (UITraitCollection) -> UITabAccessory.Environment = { $0.tabAccessoryEnvironment }
    let _: (UITabAccessory.Environment) -> UITraitCollection = { UITraitCollection(tabAccessoryEnvironment: $0) }
    let mutations: UITraitCollection.TraitMutations = { traits in
        do { let value = traits.splitViewControllerLayoutEnvironment; traits.splitViewControllerLayoutEnvironment = value }
        do { let value = traits.tabAccessoryEnvironment; traits.tabAccessoryEnvironment = value }
        do { let value = traits.headroomUsageLimit; traits.headroomUsageLimit = value }
    }
    _ = mutations
    r.record("compiled", true)
}
