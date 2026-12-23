// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSTextAlignment_init_CTTextAlignment(_ r: Recorder) {
    let _: (CTTextAlignment) -> NSTextAlignment = { NSTextAlignment($0) }
    r.record("compiled", true)
}
