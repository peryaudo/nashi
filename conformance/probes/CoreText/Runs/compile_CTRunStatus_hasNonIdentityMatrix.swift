// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunStatus_hasNonIdentityMatrix(_ r: Recorder) {
    let _: () -> CTRunStatus = { CTRunStatus.hasNonIdentityMatrix }
    r.record("compiled", true)
}
