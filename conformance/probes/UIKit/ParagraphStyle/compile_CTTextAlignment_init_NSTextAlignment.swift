// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import UIKit
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_CTTextAlignment_init_NSTextAlignment(_ r: Recorder) {
    let _: (NSTextAlignment) -> CTTextAlignment = { CTTextAlignment($0) }
    r.record("compiled", true)
}
