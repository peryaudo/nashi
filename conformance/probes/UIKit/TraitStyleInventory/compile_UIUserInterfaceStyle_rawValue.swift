// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

func probe_UIKit_TraitStyleInventory_compile_UIUserInterfaceStyle_rawValue(_ r: Recorder) {
    let _: (UIUserInterfaceStyle) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
