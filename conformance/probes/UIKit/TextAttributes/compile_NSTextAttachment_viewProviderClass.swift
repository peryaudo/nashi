// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_NSTextAttachment_viewProviderClass(_ r: Recorder) {
    let register: (AnyClass, String) -> Void = NSTextAttachment.registerViewProviderClass(_:forFileType:)
    let lookUp: (String) -> AnyClass? = NSTextAttachment.textAttachmentViewProviderClass(forFileType:)
    _ = (register, lookUp)
    r.record("compiled", true)
}
