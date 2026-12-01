// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_b2_throw_catch_nserror(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.b2_throw_catch_nserror", code: 2)
    func fail() throws { throw e }
    do {
        try fail()
        r.record("typed_caught", false)
    } catch let x as NSError {
        r.record("typed_identical", x === e)
    } catch {
        r.record("typed_other", true)
    }
    do {
        try fail()
        r.record("bare_caught", false)
    } catch {
        r.record("bare_identical", (error as NSError) === e)
    }
}
