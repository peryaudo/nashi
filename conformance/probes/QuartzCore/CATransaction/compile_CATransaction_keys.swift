// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransaction_compile_CATransaction_keys(_ r: Recorder) {
    let _: (String) -> Any? = { CATransaction.value(forKey: $0) }
    let _: (Any?, String) -> Void = { CATransaction.setValue($0, forKey: $1) }
    let _: [String] = [kCATransactionAnimationDuration, kCATransactionDisableActions,
                       kCATransactionAnimationTimingFunction, kCATransactionCompletionBlock]
    r.record("compiled", true)
}
