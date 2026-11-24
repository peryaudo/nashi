// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_customPlaygroundQuickLook(_ r: Recorder) {
    let reference: KeyPath<URL, PlaygroundQuickLook> = \URL.customPlaygroundQuickLook
    _ = reference
    r.record("compiled", true)
}
