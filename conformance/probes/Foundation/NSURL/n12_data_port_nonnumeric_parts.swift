// SPDX-License-Identifier: Apache-2.0
// N12: host, port and path of the data URL made from the bytes of http://host:port:99/.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_n12_data_port_nonnumeric_parts(_ r: Recorder) {
    let n = NSURL(dataRepresentation: Data("http://host:port:99/".utf8), relativeTo: nil)
    let host: String? = n.host
    let path: String? = n.path
    r.record("host", host)
    r.record("port", n.port?.intValue)
    r.record("path", path)
    r.record("scheme", n.scheme)
}
