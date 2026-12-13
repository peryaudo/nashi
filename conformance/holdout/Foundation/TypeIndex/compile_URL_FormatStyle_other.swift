// SPDX-License-Identifier: Apache-2.0
// Compile probe of URL.FormatStyle through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URL_FormatStyle_other(_ r: Recorder) {
    r.record("name", String(describing: URL.FormatStyle.self))
}
