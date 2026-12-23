// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class TextAttributesStewardOne: NSObject {}
private final class TextAttributesStewardTwo: NSObject {}

func probe_UIKit_TextAttributes_frosty_acorn_guest_stewards(_ r: Recorder) {
    let type = "dev.nashi.probe.stewards-withheld"
    func current() -> ObjectIdentifier? {
        NSTextAttachment.textAttachmentViewProviderClass(forFileType: type).map { ObjectIdentifier($0) }
    }
    r.record("startsNil", current() == nil)
    NSTextAttachment.registerViewProviderClass(TextAttributesStewardOne.self, forFileType: type)
    NSTextAttachment.registerViewProviderClass(TextAttributesStewardTwo.self, forFileType: type)
    NSTextAttachment.registerViewProviderClass(TextAttributesStewardOne.self, forFileType: type)
    r.record("one", current() == ObjectIdentifier(TextAttributesStewardOne.self))
    r.record("two", current() == ObjectIdentifier(TextAttributesStewardTwo.self))
}
