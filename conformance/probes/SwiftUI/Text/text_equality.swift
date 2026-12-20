// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_Text_text_equality(_ r: Recorder) {
    let s = "sample"
    r.record("verbatimAndLiteral", Text(verbatim: s) == Text("sample"))
    r.record("verbatimAndStored", Text(verbatim: s) == Text(s))
    r.record("font", Text(s).font(.body) == Text(s).font(.title))
    r.record("bold", Text(s) == Text(s).bold())
    r.record("table", Text("sample", tableName: "A") == Text("sample", tableName: "B"))
}
