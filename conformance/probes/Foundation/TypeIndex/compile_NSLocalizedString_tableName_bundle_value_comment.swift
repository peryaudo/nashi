// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSLocalizedString(_:tableName:bundle:value:comment:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSLocalizedString_tableName_bundle_value_comment(_ r: Recorder) {
    let ref = NSLocalizedString(_:tableName:bundle:value:comment:)
    _ = ref
    r.record("compiled", true)
}
