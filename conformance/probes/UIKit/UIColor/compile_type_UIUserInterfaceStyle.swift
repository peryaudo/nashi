// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

func probe_UIKit_UIColor_compile_type_UIUserInterfaceStyle(_ r: Recorder) {
    let _: UIUserInterfaceStyle.Type = UIUserInterfaceStyle.self
    r.record("compiled", true)
}
