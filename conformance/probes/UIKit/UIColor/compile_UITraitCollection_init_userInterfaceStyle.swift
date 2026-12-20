// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

func probe_UIKit_UIColor_compile_UITraitCollection_init_userInterfaceStyle(_ r: Recorder) {
    let _: (UIUserInterfaceStyle) -> UITraitCollection = { UITraitCollection(userInterfaceStyle: $0) }
    r.record("compiled", true)
}
