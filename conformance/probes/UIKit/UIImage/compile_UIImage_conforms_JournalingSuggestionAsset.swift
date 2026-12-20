// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import JournalingSuggestions
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_conforms_JournalingSuggestionAsset(_ r: Recorder) {
    func require<T: JournalingSuggestionAsset>(_: T.Type) {}
    require(UIImage.self)
    r.record("compiles", true)
}
