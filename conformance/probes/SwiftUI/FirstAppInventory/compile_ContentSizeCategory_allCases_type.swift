// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ContentSizeCategory_allCases_type(_ r: Recorder) {
    let reference = { () -> [ContentSizeCategory] in ContentSizeCategory.allCases }
    _ = reference
    r.record("compiles", true)
}
