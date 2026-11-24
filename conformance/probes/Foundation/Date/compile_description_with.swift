// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_description_with(_ r: Recorder) {
    let describe: (Date) -> (Locale?) -> String = Date.description(with:)
    _ = describe
    r.record("compiled", true)
}
