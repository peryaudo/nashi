// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit
#if canImport(JournalingSuggestions)
import JournalingSuggestions
#endif

@MainActor
func probe_UIKit_UIImage_compile_UIImage_conforms_JournalingSuggestionAsset(_ r: Recorder) {
    #if canImport(JournalingSuggestions)
    func require<T: JournalingSuggestionAsset>(_: T.Type) {}
    require(UIImage.self)
    r.record("moduleAvailable", true)
    #else
    r.record("moduleAvailable", false)
    #endif
}
