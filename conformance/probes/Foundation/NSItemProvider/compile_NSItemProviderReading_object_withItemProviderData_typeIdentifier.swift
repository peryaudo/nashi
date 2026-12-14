// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProviderReading_object_withItemProviderData_typeIdentifier(_ r: Recorder) {
    let check = {
        let _: NSString? = try? NSString.object(withItemProviderData: Data(), typeIdentifier: "public.text")
    }
    _ = check
    r.record("compiled", true)
}
