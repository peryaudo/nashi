// SPDX-License-Identifier: Apache-2.0

internal import Synchronization
internal import NashiRuntime

// Fonts of iOS that Nashi does not carry, asked for by PostScript name and drawn with an OFL face
// of the same kind (docs/spec/SwiftUI/NamedSystemFonts.md). The face answers to iOS's names; its
// glyphs, widths and metrics are its own.
enum NamedSystemFonts {
    private struct Entry: Sendable {
        let postScript, family, fullName: String
        let variable, file: String
    }

    private static let table = [
        Entry(postScript: "HiraMaruProN-W4", family: "Hiragino Maru Gothic ProN",
              fullName: "Hiragino Maru Gothic ProN W4",
              variable: "NASHI_NAMED_FONT_MARU_GOTHIC", file: "ZenMaruGothic-Regular.ttf")
    ]

    private static let loaded = Mutex<[String: FontFace]>([:])

    // Letters' case does not matter, as for a registered face (SwiftUI/CustomFonts O4).
    static func face(named name: String) -> FontFace? {
        let key = name.lowercased()
        guard let entry = table.first(where: { $0.postScript.lowercased() == key }) else { return nil }
        return loaded.withLock { loaded in
            if let face = loaded[key] { return face }
            let (face, path) = SystemFontFaces.load(entry.variable, bundled: ".nashi-named-fonts/" + entry.file)
            guard let face else { fatalError("\(entry.variable) is absent and no readable font exists at \(path)") }
            face.standsFor(postScript: entry.postScript, family: entry.family, fullName: entry.fullName)
            loaded[key] = face
            return face
        }
    }
}

extension FontFace {
    // The other entries of the name table are the substitute's, which are not iOS's.
    func standInName(_ id: UInt32) -> String {
        switch id {
        case 1: return family
        case 4: return fullName
        case 6: return postScript
        default: nashiUnimplemented("CTFontCopyName(_:_:)")
        }
    }
}
