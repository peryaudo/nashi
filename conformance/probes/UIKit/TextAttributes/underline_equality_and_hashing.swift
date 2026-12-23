// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_underline_equality_and_hashing(_ r: Recorder) {
    let joined: NSUnderlineStyle = [.single, .thick]
    let other = NSUnderlineStyle.double
    r.record("equal", joined == other)
    r.record("rebuilt", NSUnderlineStyle(rawValue: joined.rawValue) == joined)
    r.record("setCount", Set<NSUnderlineStyle>([.single, .single, .thick, joined, other]).count)
    r.record("order", NSUnderlineStyle([.byWord, .single]) == NSUnderlineStyle([.single, .byWord]))
}
