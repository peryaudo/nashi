// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_TextModifiers_selection_allows_selection(_ r: Recorder) {
r.record("enabled", EnabledTextSelectability.allowsSelection)
r.record("disabled", DisabledTextSelectability.allowsSelection)
}
