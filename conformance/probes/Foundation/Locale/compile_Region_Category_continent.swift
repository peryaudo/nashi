// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Region_Category_continent(_ r: Recorder) {
    let v0: Locale.Region.Category = Locale.Region.Category.continent; _ = v0
    r.record("compiled", true)
}
