// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_customPlaygroundQuickLook(_ r: Recorder) {
    let path: KeyPath<Date, PlaygroundQuickLook> = \Date.customPlaygroundQuickLook
    _ = path
    r.record("compiled", true)
}
