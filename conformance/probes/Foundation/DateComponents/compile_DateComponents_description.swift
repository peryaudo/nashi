// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_description(_ r: Recorder) {
    let path: KeyPath<DateComponents, String> = \DateComponents.description
    _ = path
    r.record("compiled", true)
}
