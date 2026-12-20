// SPDX-License-Identifier: Apache-2.0
import UIKit
import SwiftUI
import ProbeKit

func probe_UIKit_TraitStyleInventory_compile_UIUserInterfaceStyle_init_colorScheme(_ r: Recorder) {
    let _: (ColorScheme?) -> UIUserInterfaceStyle = { UIUserInterfaceStyle($0) }
    r.record("compiled", true)
}
