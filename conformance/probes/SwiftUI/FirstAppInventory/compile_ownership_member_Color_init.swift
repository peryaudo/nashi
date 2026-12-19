// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import UIKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Color_init(_ r: Recorder) {
    let reference = { SwiftUI.Color(UIKit.UIColor.red) }
    _ = reference
    r.record("compiles", true)
}
