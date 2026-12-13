// SPDX-License-Identifier: Apache-2.0
// Compile probe of Date.FormatStyle through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Date_FormatStyle_name(_ r: Recorder) {
    r.record("name", String(describing: Date.FormatStyle.self))
}
