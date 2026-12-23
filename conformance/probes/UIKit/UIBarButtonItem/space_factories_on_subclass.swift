// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class Derived: UIBarButtonItem {}

@MainActor
func probe_UIKit_UIBarButtonItem_space_factories_on_subclass(_ r: Recorder) {
    let flexible: UIBarButtonItem = Derived.flexibleSpace()
    let fixed: UIBarButtonItem = Derived.fixedSpace(7)
    let bare: UIBarButtonItem = Derived.fixedSpace()
    r.record("flexible", type(of: flexible) == Derived.self)
    r.record("fixed", type(of: fixed) == Derived.self)
    r.record("bare", type(of: bare) == Derived.self)
    r.record("width", fixed.width)
}
