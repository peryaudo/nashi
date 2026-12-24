// SPDX-License-Identifier: Apache-2.0
// Compile probe of the contents of Text.
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TextContents_compile_text_contents(_ r: Recorder) {
    let reference = {

        let date = Date(timeIntervalSince1970: 0)
        let string = AttributedString("a")
        let _: Text = Text(1, format: .number)
        let _: Text = Text(1, format: IntegerFormatStyle<Int>().attributed)
        let _: Text = Text(date, style: .date)
        let _: Text = Text(string)
        let _: Text = Text("a") + Text("b")
        let _: Text = Text("a").foregroundColor(.red)
        let _: Text = Text("a").foregroundColor(nil)
        let _: LocalizedStringKey = "\(Text("a")) \(string) \(string[string.startIndex..<string.endIndex])"
        let _: LocalizedStringKey = "\(1, format: .number) \(1, format: IntegerFormatStyle<Int>().attributed) \(date, style: .time)"
    }
    _ = reference
    r.record("compiles", true)
}
