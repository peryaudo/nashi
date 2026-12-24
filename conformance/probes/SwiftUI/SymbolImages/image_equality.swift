// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_image_equality(_ r: Recorder) {
    let name = "trash"
    r.record("sameName", Image(systemName: "trash") == Image(systemName: name))
    r.record("otherName", Image(systemName: "trash") == Image(systemName: "xmark"))
    r.record("nilVariable", Image(systemName: "trash") == Image(systemName: "trash", variableValue: nil))
    r.record("variable", Image(systemName: "trash") == Image(systemName: "trash", variableValue: 0.5))
    r.record("resizableAgainstPlain", Image(systemName: "trash") == Image(systemName: "trash").resizable())
    r.record("resizableSame", Image(systemName: "trash").resizable() == Image(systemName: "trash").resizable())
    r.record("sameVariable", Image(systemName: "waveform", variableValue: 0.5) == Image(systemName: "waveform", variableValue: 0.5))
    r.record("otherVariable", Image(systemName: "waveform", variableValue: 0.5) == Image(systemName: "waveform", variableValue: 1))
    r.record("twoAbsent", Image(systemName: "Trash") == Image(systemName: "Xmark"))
    let uikit = UIImage(systemName: "trash")
    r.record("againstUIImage", uikit.map { Image(systemName: "trash") == Image(uiImage: $0) } ?? false)
}
