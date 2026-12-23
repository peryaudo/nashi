// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

func probe_UIKit_TextAttributes_compile_NSUnderlineStyle_init_LineStyle(_ r: Recorder) {
    let convert: (Text.LineStyle) -> NSUnderlineStyle = { NSUnderlineStyle($0) }
    _ = convert
    r.record("compiled", true)
}
