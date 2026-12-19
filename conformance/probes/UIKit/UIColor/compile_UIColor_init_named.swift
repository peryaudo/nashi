// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_init_named(_ r: Recorder) {
    let _: (String) -> UIColor? = UIColor.init(named:)
    r.record("compiled", true)
}
