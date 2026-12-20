// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIApplication_OpenExternalURLOptionsKey_universalLinksOnly(_ r: Recorder) {
    let _: UIApplication.OpenExternalURLOptionsKey = UIApplication.OpenExternalURLOptionsKey.universalLinksOnly
    r.record("compiles", true)
}
