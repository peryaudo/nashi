// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransaction_compile_CATransaction_transactions(_ r: Recorder) {
    let _: () -> Void = { CATransaction.begin() }
    let _: () -> Void = { CATransaction.commit() }
    let _: () -> Void = { CATransaction.flush() }
    let _: () -> Void = { CATransaction.lock() }
    let _: () -> Void = { CATransaction.unlock() }
    r.record("compiled", true)
}
