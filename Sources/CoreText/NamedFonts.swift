// SPDX-License-Identifier: Apache-2.0

internal import NashiFontBackend

// What a name no font has gives in Core Text: Helvetica (docs/spec/SwiftUI/NamedSystemFonts.md R5).

// Names with a leading dot are the system font's, as is the one Nashi reports for it.
func nashiGivesHelvetica(_ name: String?) -> Bool {
    guard let name else { return false }
    return !name.hasPrefix(".") && !name.hasPrefix("NashiSystem")
}

extension CTFont {
    var nashiHelveticaFamily: String? { isHelvetica ? "Helvetica" : nil }
    // Another weight or slant of the substitute keeps the name Nashi gives its system faces.
    var nashiHelveticaPostScriptName: String? {
        isHelvetica && face === SystemFontFaces.regular ? "Helvetica" : nil
    }
    /// Whether a descriptor holding only this name stands for the default face again.
    var nashiNameRestoresDefaultFace: Bool {
        nashiHelveticaPostScriptName != nil || CTFontCopyPostScriptName(self) == "NashiSystemFont-Regular"
    }
}
