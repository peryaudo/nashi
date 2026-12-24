// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_flint_marigold_dozing(_ r: Recorder) {
    r.record("sameName", Image(systemName: "folder") == Image(systemName: "folder"))
    r.record("otherName", Image(systemName: "folder") == Image(systemName: "bell"))
    r.record("sameValue", Image(systemName: "waveform", variableValue: 0.25) == Image(systemName: "waveform", variableValue: 0.25))
    r.record("otherValue", Image(systemName: "waveform", variableValue: 0.25) == Image(systemName: "waveform", variableValue: 0.75))
    r.record("twoAbsent", Image(systemName: "Folder") == Image(systemName: "Bell"))
}
