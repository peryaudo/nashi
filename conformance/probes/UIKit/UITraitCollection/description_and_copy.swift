// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_description_and_copy(_ r: Recorder) {
    let c = UITraitCollection(userInterfaceStyle: .dark)
    r.record("namesClass", c.description.contains("UITraitCollection"))
    r.record("mentionsDark", c.description.contains("Dark"))
    r.record("mentionsStyle", c.description.contains("UserInterfaceStyle"))
    r.record("emptyMentionsStyle", UITraitCollection().description.contains("UserInterfaceStyle"))
    let copy = c.copy() as AnyObject
    r.record("copyIdentical", copy === c)
    r.record("copyEqual", c.isEqual(copy))
}
