// SPDX-License-Identifier: Apache-2.0
// Property dictionaries of PNG inputs that no probe holds: compressed and damaged text,
// Exif values out of range, and another gamma. The files are 1 x 1, made with Python's zlib.
import Foundation
import ImageIO

var checks = 0
func check(_ condition: Bool, _ what: String, line: UInt = #line) {
    checks += 1
    if !condition { print("line \(line): \(what)") }
}
func properties(_ text: String) -> [String: Any] {
    let source = CGImageSourceCreateWithData(Data(base64Encoded: text)! as CFData, nil)!
    return CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any] ?? [:]
}
func nested(_ properties: [String: Any], _ key: String) -> [String: Any] {
    properties[key] as? [String: Any] ?? [:]
}

// Latin-1, deflated and UTF-8 text; a chunk with a wrong CRC and one that does not inflate.
let texts = properties("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAACnRFWHRUaXRsZQBjYWbpAKszegAAABt6VFh0RGVzY3JpcHRpb24AAHicK0hMzk5NAQAIhgJprXncowAAABtpVFh0Q29tbWVudAABAGVuAAB4nEtOTDu8EgAG2QKX/W/n8AAAAAt0RVh0QXV0aG9yAGxvc3QZ3hF2AAAAFXpUWHRTb2Z0d2FyZQAAbm90IGRlZmxhdGVakeslAAAADElEQVR4nGNgZGIGAAAOAAfXb+R4AAAAAElFTkSuQmCC")
let png = nested(texts, "{PNG}")
check(png["Title"] as? String == "caf\u{e9}", "tEXt: \(png)")
check(png["Description"] as? String == "packed", "zTXt: \(png)")
check(png["Comment"] as? String == "caf\u{e9}", "iTXt: \(png)")
check(Set(png.keys) == ["Title", "Description", "Comment", "InterlaceType"], "damaged text: \(png)")

let exif = properties("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAAWmVYSWZNTQAqAAAACAAFAQ4AAgAAAGQAAA+gARIAAwAAAAH//wAAARoABQAAAAEAAABKARsABQAAAAEAAABSASgAAwAAAAEAAwAAAAAAAAAAAEgAAAAAAAAASAAAAAErQU8gAAAADElEQVR4nGNgZGIGAAAOAAfXb+R4AAAAAElFTkSuQmCC")
let tiff = nested(exif, "{TIFF}")
check(exif["Orientation"] as? Int == 1 && tiff["Orientation"] as? Int == 1, "orientation: \(exif)")
check(Set(tiff.keys) == ["Orientation", "YResolution", "ResolutionUnit"], "TIFF keys: \(tiff)")
check(exif["DPIWidth"] == nil && exif["DPIHeight"] == nil, "DPI: \(exif)")

let short = properties("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAACGVYSWZNTQAq////8Ba+/AAAAAAMSURBVHicY2BkYgYAAA4AB9dv5HgAAAAASUVORK5CYII=")
check(short["PixelWidth"] as? Int == 1 && short["{TIFF}"] == nil && short["Orientation"] == nil, "no directory: \(short)")

let other = properties("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAABGdBTUEAAYagMeiWXwAAAAlwSFlzAAAAAAAAAAAB6mUWpAAAAAxJREFUeJxjYGRiBgAADgAH12/keAAAAABJRU5ErkJggg==")
let chunks = nested(other, "{PNG}")
check(chunks["Gamma"] as? Double == 1 && other["ProfileName"] == nil, "gamma: \(other)")
check(chunks["XPixelsPerMeter"] as? Int == 0 && other["DPIWidth"] == nil, "zero density: \(other)")

print("checks: \(checks)")
