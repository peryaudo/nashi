// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_system_space_items_against_factories(_ r: Recorder) {
    let flexible = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
    let fixed = UIBarButtonItem(barButtonSystemItem: .fixedSpace, target: nil, action: nil)
    let flexibleFactory = UIBarButtonItem.flexibleSpace()
    let fixedFactory = UIBarButtonItem.fixedSpace(0)
    for (name, item) in [("flexible", flexible), ("fixed", fixed), ("flexibleFactory", flexibleFactory), ("fixedFactory", fixedFactory)] {
        r.record(name + ".hidesShared", item.hidesSharedBackground)
    }
    r.record("flexibleEqualsFactory", flexible == flexibleFactory)
    r.record("fixedEqualsFactory", fixed == fixedFactory)
}
