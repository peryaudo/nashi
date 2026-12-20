// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

func probe_UIKit_UIColor_compile_UITraitCollection_userInterfaceStyle(_ r: Recorder) {
    let _: (UITraitCollection) -> UIUserInterfaceStyle = { $0.userInterfaceStyle }
    r.record("compiled", true)
}
