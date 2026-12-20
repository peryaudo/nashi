// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_Text_key_equality(_ r: Recorder) {
    let a = 7
    let b = 8
    let first: LocalizedStringKey = "Count \(a)"
    let same: LocalizedStringKey = "Count \(a)"
    let other: LocalizedStringKey = "Count \(b)"
    r.record("plain", LocalizedStringKey("a") == LocalizedStringKey("a"))
    let copied = first
    r.record("copy", first == copied)
    r.record("same", first == same)
    r.record("different", first == other)
    r.record("rendered", first == LocalizedStringKey("Count 7"))
}
