// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class TextAttributesProviderFirst: NSObject {}
private final class TextAttributesProviderSecond: NSObject {}

func probe_UIKit_TextAttributes_view_provider_registration(_ r: Recorder) {
    let type = "dev.nashi.probe.registration-public"
    func matches(_ expected: AnyClass) -> Bool {
        NSTextAttachment.textAttachmentViewProviderClass(forFileType: type)
            .map { ObjectIdentifier($0) } == ObjectIdentifier(expected)
    }
    NSTextAttachment.registerViewProviderClass(TextAttributesProviderFirst.self, forFileType: type)
    r.record("first", matches(TextAttributesProviderFirst.self))
    NSTextAttachment.registerViewProviderClass(TextAttributesProviderSecond.self, forFileType: type)
    r.record("second", matches(TextAttributesProviderSecond.self))
    r.record("firstAfter", matches(TextAttributesProviderFirst.self))
    r.record("otherTypeIsNil", NSTextAttachment.textAttachmentViewProviderClass(
        forFileType: type + ".other") == nil)
}
