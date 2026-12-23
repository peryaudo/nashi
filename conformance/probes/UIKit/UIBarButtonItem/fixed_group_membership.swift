// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_fixed_group_membership(_ r: Recorder) {
    let item = UIBarButtonItem()
    r.record("before", item.buttonGroup == nil)
    let group = item.creatingFixedGroup()
    r.record("joined", item.buttonGroup === group)
    let next = item.creatingFixedGroup()
    r.record("distinct", group !== next)
    r.record("moved", item.buttonGroup === next)
    withExtendedLifetime((group, next)) {}
}
