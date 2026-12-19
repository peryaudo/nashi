// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_init(_ r: Recorder) {
    let _: () -> UIColor = { UIColor() }
    r.record("compiled", true)
}
