// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_contains_nil_and_empty(_ r: Recorder) {
    let c = UITraitCollection(userInterfaceStyle: .dark)
    r.record("nil", c.containsTraits(in: nil))
    r.record("emptyArgument", c.containsTraits(in: UITraitCollection()))
    r.record("emptyReceiver", UITraitCollection().containsTraits(in: c))
    r.record("emptyBoth", UITraitCollection().containsTraits(in: UITraitCollection()))
    r.record("emptyReceiverNil", UITraitCollection().containsTraits(in: nil))
}
