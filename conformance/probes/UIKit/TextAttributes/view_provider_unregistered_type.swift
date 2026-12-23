// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_view_provider_unregistered_type(_ r: Recorder) {
    let found = NSTextAttachment.textAttachmentViewProviderClass(
        forFileType: "dev.nashi.probe.never-registered")
    r.record("isNil", found == nil)
    r.record("emptyIsNil", NSTextAttachment.textAttachmentViewProviderClass(forFileType: "") == nil)
}
