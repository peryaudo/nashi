// SPDX-License-Identifier: Apache-2.0
// Compile probe of URL.FormatStyle as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URL_FormatStyle_other(_ r: Recorder) {
    let type: Any.Type = URL.FormatStyle.self
    r.record("isType", type == type)
}
