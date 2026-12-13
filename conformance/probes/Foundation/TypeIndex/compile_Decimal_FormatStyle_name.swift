// SPDX-License-Identifier: Apache-2.0
// Compile probe of Decimal.FormatStyle through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Decimal_FormatStyle_name(_ r: Recorder) {
    r.record("name", String(describing: Decimal.FormatStyle.self))
}
