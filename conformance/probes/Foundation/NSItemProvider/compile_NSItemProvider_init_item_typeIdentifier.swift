// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_init_item_typeIdentifier(_ r: Recorder) {
    let _: ((any NSSecureCoding)?, String?) -> NSItemProvider = NSItemProvider.init(item:typeIdentifier:)
    r.record("compiled", true)
}
