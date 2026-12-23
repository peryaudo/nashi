// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_variant_matrix_replaced(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL? {
        let manager = FileManager.default
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf"),
           manager.fileExists(atPath: bundled.path) {
            return bundled
        }
        #if !canImport(Darwin)
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + filename + ".ttf")
            if manager.fileExists(atPath: candidate.path) { return candidate }
            let parent = directory.deletingLastPathComponent()
            if parent.path == directory.path { break }
            directory = parent
        }
        #endif
        return nil
    }
    var registered: [URL] = []
    defer {
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
    }
    for file in ["BIZUDGothic-Regular", "BIZUDGothic-Bold"] {
        guard let url = fontURL(file) else {
            r.record("testFontAvailable", false)
            return
        }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
        guard CTFontCopyPostScriptName(CTFontCreateWithName(file as CFString, 12, nil)) as String == file else {
            r.record("testFontAvailable", false)
            return
        }
    }
    func safe(_ text: String) -> String {
        let inputs = ["", "Regular", "Bold", "regular", "bold", "NoSuchFace", "NoSuchFont-Regular", "NoSuch Family",
                      "Readable Name", "Another Label"]
        if text.lowercased().hasPrefix("biz") || inputs.contains(text) { return text }
        return "other"
    }
    func face(_ font: UIFont) -> [String: Any] {
        return ["fontName": safe(font.fontName), "pointSize": Double(font.pointSize)]
    }
    func matrix(_ m: CGAffineTransform) -> [Double] {
        return [Double(m.a), Double(m.b), Double(m.c), Double(m.d), Double(m.tx), Double(m.ty)]
    }
    let base = UIFontDescriptor(name: "BIZUDGothic-Regular", size: 20)
    let changed = base.withMatrix(CGAffineTransform(a: 1.5, b: 0, c: 0.25, d: 1, tx: 4, ty: 5))
    r.record("keys", changed.fontAttributes.keys.map { $0.rawValue }.sorted())
    r.record("matrix", matrix(changed.matrix))
    r.record("pointSize", Double(changed.pointSize))
    let font = UIFont(descriptor: changed, size: 0)
    r.record("font", face(font))
    r.record("width", Double(("ABCD" as NSString).size(withAttributes: [.font: font]).width))
    r.record("receiverMatrix", matrix(base.matrix))
}
