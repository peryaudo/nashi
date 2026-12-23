// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_italic_factory_equality(_ r: Recorder) {
    let italic = UIFont.italicSystemFont(ofSize: 17)
    let plain = UIFont.systemFont(ofSize: 17)
    r.record("itself", italic == UIFont.italicSystemFont(ofSize: 17))
    r.record("plain", italic == plain)
    let converted = plain.fontDescriptor.withSymbolicTraits(.traitItalic)
    r.record("descriptor", converted.map { italic == UIFont(descriptor: $0, size: 17) })
}
