// SPDX-License-Identifier: Apache-2.0
// U19: identifiers of a line, a framesetter and an image source.
import Foundation
import CoreFoundation
import CoreText
import ImageIO
import ProbeKit

func probe_CoreFoundation_Basics_type_id_text_and_image_source_kinds(_ r: Recorder) {
    let png = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==")!
    let font = CTFontCreateWithName("Helvetica" as CFString, 12, nil)
    let text = NSAttributedString(string: "a", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font])
    let values: [(String, Any)] = [
        ("object", NSObject()),
        ("attributed", text),
        ("line", CTLineCreateWithAttributedString(text as CFAttributedString)),
        ("framesetter", CTFramesetterCreateWithAttributedString(text as CFAttributedString)),
        ("image_source", CGImageSourceCreateWithData(png as CFData, nil)!),
    ]
    // For each name, the first name in the list whose identifier it shares.
    let ids = values.map { CFGetTypeID($0.1 as CFTypeRef) }
    for (index, value) in values.enumerated() {
        r.record(value.0, values[ids.firstIndex(of: ids[index])!].0)
    }
}
