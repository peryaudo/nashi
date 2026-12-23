// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_StringAttributes_underline_raw_and_sets(_ r: Recorder) {
    func fontURL(_ filename: String) -> URL {
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf") {
            return bundled
        }
        #if !canImport(Darwin)
        // The target's host runs beneath the checkout and builds staged copies of the sources.
        var directory = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + filename + ".ttf")
            if FileManager.default.fileExists(atPath: candidate.path) { return candidate }
            let parent = directory.deletingLastPathComponent()
            if parent.path == directory.path { break }
            directory = parent
        }
        #endif
        var source = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { source.deleteLastPathComponent() }
        let fromSource = source.appendingPathComponent("fonts/" + filename + ".ttf")
        if FileManager.default.fileExists(atPath: fromSource.path) { return fromSource }
        return URL(fileURLWithPath: "conformance/fonts/" + filename + ".ttf")
    }
    let regular = "LiberationSans", bold = "LiberationSans-Bold", gothic = "BIZUDGothic-Regular"
    var registered: [URL] = []
    for file in ["LiberationSans-Regular", "LiberationSans-Bold", "BIZUDGothic-Regular"] {
        let url = fontURL(file)
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
            registered.append(url)
        }
    }
    defer {
        for url in registered {
            _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil)
        }
    }
    for name in [regular, bold, gothic] {
        let made = CTFontCreateWithName(name as CFString, 12, nil)
        if CTFontCopyPostScriptName(made) as String != name {
            r.record("testFontAvailable", false)
            return
        }
    }
    func font(_ name: String, _ size: CGFloat) -> CTFont { CTFontCreateWithName(name as CFString, size, nil) }
    let empty: CTUnderlineStyle = []
    r.record("emptyStyle", Int(empty.rawValue))
    r.record("initStyle", Int(CTUnderlineStyle().rawValue))
    r.record("unknownStyle", Int(CTUnderlineStyle(rawValue: 0x40).rawValue))
    r.record("negativeStyle", Int(CTUnderlineStyle(rawValue: -1).rawValue))
    let joined: CTUnderlineStyle = [.single, .thick]
    r.record("joined", Int(joined.rawValue))
    r.record("joinedContainsDouble", joined.contains(.double))
    r.record("doubleContainsSingle", CTUnderlineStyle.double.contains(.single))
    let none: CTUnderlineStyleModifiers = []
    r.record("emptyModifiers", Int(none.rawValue))
    r.record("emptyEqualsSolid", none == CTUnderlineStyleModifiers.patternSolid)
    r.record("unknownModifiers", Int(CTUnderlineStyleModifiers(rawValue: 0x1000).rawValue))
    r.record("dashDotContainsDot", CTUnderlineStyleModifiers.patternDashDot.contains(.patternDot))
}
