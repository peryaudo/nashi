// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoding.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoding_init_coder(_ r: Recorder) {
    func make<T: NSCoding>(_ type: T.Type, _ coder: NSCoder) -> T? { T(coder: coder) }
    let f: (NSString.Type, NSCoder) -> NSString? = make
    _ = f
    r.record("compiled", true)
}
