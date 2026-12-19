// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_description(_ r: Recorder) {
    let _: (UIColor) -> String = { $0.description }
    r.record("compiled", true)
}
