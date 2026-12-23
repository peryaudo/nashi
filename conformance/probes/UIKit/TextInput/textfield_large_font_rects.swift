// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_TextInput_textfield_large_font_rects(_ r: Recorder) {
    let manager = FileManager.default
    var fontFile = Bundle.main.url(forResource: "LiberationSans-Regular", withExtension: "ttf")
    #if !canImport(Darwin)
    // ProbeHost runs in an empty directory beneath the checkout.
    var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
    for _ in 0..<32 where fontFile == nil {
        let candidate = directory.appendingPathComponent("conformance/fonts/LiberationSans-Regular.ttf")
        if manager.fileExists(atPath: candidate.path) { fontFile = candidate }
        directory = directory.deletingLastPathComponent()
    }
    #endif
    guard let url = fontFile, manager.fileExists(atPath: url.path) else {
        r.record("testFontAvailable", false)
        return
    }
    let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    func numbers(_ rect: CGRect) -> [Double] {
        if rect.isNull { return [] }
        return [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].map { (Double($0) * 1_000_000).rounded() / 1_000_000 }
    }
    let styles: [(String, UITextField.BorderStyle)] = [("none", .none), ("line", .line), ("bezel", .bezel), ("roundedRect", .roundedRect)]
    guard let font = UIFont(name: "LiberationSans", size: 40) else {
        r.record("testFontAvailable", false)
        return
    }
    let bounds = [CGRect(x: 0, y: 0, width: 200, height: 34), CGRect(x: 0, y: 0, width: 100, height: 60),
                  CGRect(x: 13, y: 27, width: 180, height: 44)]
    for (name, style) in styles {
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 34))
        field.borderStyle = style
        field.font = font
        field.placeholder = "Hint"
        r.record(name + "Text", bounds.map { numbers(field.textRect(forBounds: $0)) })
        r.record(name + "Placeholder", bounds.map { numbers(field.placeholderRect(forBounds: $0)) })
    }
}
