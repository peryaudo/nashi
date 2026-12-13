// SPDX-License-Identifier: Apache-2.0
// Compile probe of userActivity(_:didReceive:outputStream:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_delegate_userActivity_didReceive(_ r: Recorder) {
    func use(_ d: any NSUserActivityDelegate) {
        let f: ((NSUserActivity, InputStream, OutputStream) -> Void)? = d.userActivity(_:didReceive:outputStream:)
        _ = f
    }
    _ = use
    r.record("compiled", true)
}
