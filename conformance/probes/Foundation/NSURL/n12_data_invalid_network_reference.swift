// SPDX-License-Identifier: Apache-2.0
// N12: the bytes of //[invalid/path resolved against an http base by the absolute data creators.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_n12_data_invalid_network_reference(_ r: Recorder) {
    let base = URL(string: "http://example.com/")
    let bytes = Data("//[invalid/path".utf8)
    let viaClass = NSURL.absoluteURL(withDataRepresentation: bytes, relativeTo: base)
    let viaInit = NSURL(absoluteURLWithDataRepresentation: bytes, relativeTo: base)
    let a: String? = viaClass.absoluteString
    let b: String? = viaInit.absoluteString
    r.record("class_absolute", a)
    r.record("init_absolute", b)
    r.record("class_relative", viaClass.relativeString)
    r.record("init_relative", viaInit.relativeString)
}
