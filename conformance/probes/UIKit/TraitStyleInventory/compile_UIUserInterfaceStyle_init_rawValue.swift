// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

func probe_UIKit_TraitStyleInventory_compile_UIUserInterfaceStyle_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UIUserInterfaceStyle? = { UIUserInterfaceStyle(rawValue: $0) }
    r.record("compiled", true)
}
