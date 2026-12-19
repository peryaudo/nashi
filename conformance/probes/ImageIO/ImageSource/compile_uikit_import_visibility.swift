// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

func probe_ImageIO_ImageSource_compile_uikit_import_visibility(_ r: Recorder) {
    let _: CGImageSource.Type = CGImageSource.self
    r.record("compiled", true)
}
