// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_NSTextAttachment(_ r: Recorder) {
    let a: NSTextAttachment = NSTextAttachment()
    let fromData: (Data?, String?) -> NSTextAttachment = NSTextAttachment.init(data:ofType:)
    let fromImage: (UIImage) -> NSTextAttachment = NSTextAttachment.init(image:)
    let fromCoder: (NSCoder) -> NSTextAttachment? = NSTextAttachment.init(coder:)
    a.bounds = .zero
    let bounds: CGRect = a.bounds
    a.contents = nil
    let contents: Data? = a.contents
    a.fileType = nil
    let fileType: String? = a.fileType
    a.image = nil
    let image: UIImage? = a.image
    a.fileWrapper = nil
    let wrapper: FileWrapper? = a.fileWrapper
    a.allowsTextAttachmentView = true
    let allows: Bool = a.allowsTextAttachmentView
    let uses: Bool = a.usesTextAttachmentView
    a.lineLayoutPadding = 0
    let padding: CGFloat = a.lineLayoutPadding
    let character: Int = NSTextAttachment.character
    _ = (fromData, fromImage, fromCoder, bounds, contents, fileType, image, wrapper)
    _ = (allows, uses, padding, character)
    r.record("compiled", true)
}
