// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_Text_font_equality(_ r: Recorder) {
    r.record("same", Font.body == Font.body)
    r.record("styles", Font.body == Font.title)
    r.record("emphasis", Font.body.bold() == Font.body)
    r.record("headline", Font.headline == Font.body.weight(.semibold))
    r.record("sameHash", Font.body.hashValue == Font.body.hashValue)
}
