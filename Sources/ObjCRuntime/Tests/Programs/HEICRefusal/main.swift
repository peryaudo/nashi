// SPDX-License-Identifier: Apache-2.0
// Files that begin as HEIF files do, with no image after the first box (ISO/IEC 23008-12 brands).
import Foundation
import ImageIO

var checks = 0
func check(_ condition: Bool, _ what: String, line: UInt = #line) {
    checks += 1
    if !condition { print("line \(line): \(what)") }
}
func file(_ major: String, _ compatible: [String]) -> Data {
    let size = 16 + 4 * compatible.count
    var data = Data([0, 0, 0, UInt8(size)])
    data.append(contentsOf: Array(("ftyp" + major).utf8) + [0, 0, 0, 0] + Array(compatible.joined().utf8))
    return data
}

func checkIncompleteHEIC(_ source: CGImageSource) {
    check(CGImageSourceGetType(source) == "public.heic", "recognized HEIC brand")
    check(CGImageSourceGetCount(source) == 0, "header contains no images")
    check(CGImageSourceCreateImageAtIndex(source, 0, nil) == nil, "header cannot yield pixels")
    print("checks: \(checks)")
}

switch CommandLine.arguments.dropFirst().first {
case "heic": checkIncompleteHEIC(CGImageSourceCreateWithData(file("heic", ["mif1"]) as CFData, nil)!)
case "heix": checkIncompleteHEIC(CGImageSourceCreateWithData(file("heix", []) as CFData, nil)!)
case "mif1": checkIncompleteHEIC(CGImageSourceCreateWithData(file("mif1", ["miaf", "heic"]) as CFData, nil)!)
case "incremental":
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, file("heic", []) as CFData, false)
    checkIncompleteHEIC(source)
default:
    // Other files of the same container are not taken for HEIC.
    for data in [file("avif", ["mif1"]), file("mif1", ["avif"]), file("isom", ["heic"]), file("heic", []).prefix(11)] {
        let source = CGImageSourceCreateWithData(Data(data) as CFData, nil)!
        check(CGImageSourceGetType(source) == nil, "\(Array(data))")
    }
    print("checks: \(checks)")
}
