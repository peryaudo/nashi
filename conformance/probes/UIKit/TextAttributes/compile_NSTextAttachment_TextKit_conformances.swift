// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextAttributes_compile_NSTextAttachment_TextKit_conformances(_ r: Recorder) {
    func requireNSTextAttachmentContainer<T: NSTextAttachmentContainer>(_ type: T.Type) {}
    requireNSTextAttachmentContainer(NSTextAttachment.self)
    func requireNSTextAttachmentLayout<T: NSTextAttachmentLayout>(_ type: T.Type) {}
    requireNSTextAttachmentLayout(NSTextAttachment.self)
    func requireUIAccessibilityContentSizeCategoryImageAdjusting<T: UIAccessibilityContentSizeCategoryImageAdjusting>(_ type: T.Type) {}
    requireUIAccessibilityContentSizeCategoryImageAdjusting(NSTextAttachment.self)
    r.record("compiled", true)
}
