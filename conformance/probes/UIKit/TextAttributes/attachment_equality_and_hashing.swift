// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private let png_attachment_equality_and_hashing = Data(base64Encoded:
    "iVBORw0KGgoAAAANSUhEUgAAAAMAAAACCAYAAACddGYaAAAAEUlEQVR42mP4z8DwH4YZkDkAm34L9Q9fJiIAAAAASUVORK5CYII=")!

func probe_UIKit_TextAttributes_attachment_equality_and_hashing(_ r: Recorder) {
    let image = UIImage(data: png_attachment_equality_and_hashing)!
    let pairs: [(String, NSTextAttachment, NSTextAttachment)] = [
        ("empty", NSTextAttachment(), NSTextAttachment()),
        ("image", NSTextAttachment(image: image), NSTextAttachment(image: image)),
        ("data", NSTextAttachment(data: png_attachment_equality_and_hashing, ofType: "public.png"),
         NSTextAttachment(data: png_attachment_equality_and_hashing, ofType: "public.png")),
    ]
    for (name, first, second) in pairs {
        r.record(name, first == second)
        r.record("\(name).hashEqual", first.hash == second.hash)
        r.record("\(name).itself", first == first)
    }
}
